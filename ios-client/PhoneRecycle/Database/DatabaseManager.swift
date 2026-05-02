import Foundation
import Combine
import GRDB

// @MainActor
class DatabaseManager: ObservableObject {
    static let shared = DatabaseManager()
    
    // Anchor Database (Never changes name)
    private let userMessageDbName = "user_message.db"
    
    // GRDB Database Queues
    var recyclingQueue: DatabaseQueue?
    var displayQueue: DatabaseQueue?
    var userMessageQueue: DatabaseQueue?
    
    // Published states for UI updates
    @Published var isDatabaseReady = false
    
    // Fetched Data
    @Published var brands: [Brand] = []
    @Published var companyInfo: CompanyInfo?
    @Published var banners: [Banner] = []
    @Published var bulletins: [Bulletin] = []
    
    private let dispatchQueue = DispatchQueue(label: "com.phonerecycle.dbqueue", qos: .userInitiated)
    
    private init() {
        setupDatabases()
    }
    
    private func setupDatabases() {
        // Use a Task to handle the transition from MainActor to background and back
        Task {
            await performSetup()
        }
    }
    
    private func performSetup() async {
        // 1. Prepare files in background
        await withCheckedContinuation { continuation in
            dispatchQueue.async {
                self.prepareInitialFilesIfNeeded()
                continuation.resume()
            }
        }
        
        do {
            let fileManager = FileManager.default
            guard let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }
            
            // 2. Initialize Anchor Database Connection
            let userMessageURL = appSupportURL.appendingPathComponent(self.userMessageDbName)
            let anchorQueue = try DatabaseQueue(path: userMessageURL.path)
            self.userMessageQueue = anchorQueue
            
            // 3. Read Local Versions using isolation-neutral Row API
            // This avoids the 'Main actor-isolated conformance' error by not using DatabaseVersion.filter
            let versions = try await anchorQueue.read { db -> (Int, Int) in
                let recyclingRow = try Row.fetchOne(db, sql: "SELECT version_number FROM database_versions WHERE database_name = ?", arguments: ["recycling"])
                let displayRow = try Row.fetchOne(db, sql: "SELECT version_number FROM database_versions WHERE database_name = ?", arguments: ["display"])
                
                let rVer = recyclingRow?["version_number"] as Int? ?? 1
                let dVer = displayRow?["version_number"] as Int? ?? 1
                return (rVer, dVer)
            }
            
            let recyclingVersion = versions.0
            let displayVersion = versions.1
            
            // 4. Connect to versioned databases
            let recyclingDbName = "recycling_v\(recyclingVersion).db"
            let displayDbName = "display_v\(displayVersion).db"
            
            self.recyclingQueue = try DatabaseQueue(path: appSupportURL.appendingPathComponent(recyclingDbName).path)
            self.displayQueue = try DatabaseQueue(path: appSupportURL.appendingPathComponent(displayDbName).path)
            
            // 5. Load Data immediately for UI
            let lang = UserDefaults.standard.string(forKey: "selectedLanguage") ?? "en"
            self.loadHomeData(languageCode: lang)
            
            // self.isDatabaseReady = true
            print("✅ Databases Ready: Recycling (v\(recyclingVersion)), Display (v\(displayVersion))")
            
            // 6. Trigger background server sync
            self.syncWithServer(currentRecyclingVersion: recyclingVersion, currentDisplayVersion: displayVersion)
            
        } catch {
            print("❌ Failed to initialize GRDB: \(error)")
        }
    }
    
    nonisolated private func prepareInitialFilesIfNeeded() {
        let fileManager = FileManager.default
        guard let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }
        
        if !fileManager.fileExists(atPath: appSupportURL.path) {
            try? fileManager.createDirectory(at: appSupportURL, withIntermediateDirectories: true, attributes: nil)
        }
        
        let destinationAnchor = appSupportURL.appendingPathComponent(userMessageDbName)
        if !fileManager.fileExists(atPath: destinationAnchor.path) {
            let initialDatabases = [userMessageDbName, "recycling_v1.db", "display_v1.db"]
            
            for dbName in initialDatabases {
                let destURL = appSupportURL.appendingPathComponent(dbName)
                if let bundleURL = Bundle.main.url(forResource: dbName, withExtension: nil) {
                    try? fileManager.copyItem(at: bundleURL, to: destURL)
                }
            }
        }
    }
    
    // MARK: - Data Fetching
    
    func loadHomeData(languageCode: String) {
        // Since DatabaseManager is @MainActor, this runs safely on the main thread
        // and uses the background-safe .read accessors of GRDB
        Task {
            do {
                let fetchedBrands = try await recyclingQueue?.read { db in
                    try Brand.order(Column("sort_number")).fetchAll(db)
                } ?? []
                
                let fetchedCompanyInfo = try await displayQueue?.read { db in
                    try CompanyInfo.filter(Column("language_code") == languageCode).fetchOne(db)
                }
                
                let fetchedBanners = try await displayQueue?.read { db in
                    try Banner.filter(Column("language_code") == languageCode).order(Column("sort_number")).fetchAll(db)
                } ?? []
                
                let fetchedBulletins = try await displayQueue?.read { db in
                    try Bulletin.filter(Column("language_code") == languageCode).order(Column("sort_number")).fetchAll(db)
                } ?? []
                
                
                // Switch back to the main thread to update the state (refresh the UI).
                await MainActor.run {
                    self.brands = fetchedBrands
                    self.companyInfo = fetchedCompanyInfo
                    self.banners = fetchedBanners
                    self.bulletins = fetchedBulletins
                    self.isDatabaseReady = true
                }
            } catch {
                print("❌ Failed to load home data: \(error)")
            }
        }
    }
    
    // MARK: - Global Search
    
    func searchProducts(query: String) async -> [PhoneDetail] {
        guard !query.isEmpty else { return [] }
        do {
            return try await recyclingQueue?.read { db in
                try PhoneDetail
                    .filter(Column("model_name").like("%\(query)%"))
                    .order(Column("sort_number"))
                    .fetchAll(db)
            } ?? []
        } catch {
            print("❌ Search failed: \(error)")
            return []
        }
    }
    
    // MARK: - Server Sync
        
    private func syncWithServer(currentRecyclingVersion: Int, currentDisplayVersion: Int) {
        Task.detached(priority: .background) {
            print("🔄 Checking server for database updates...")
            do {
                let serverVersions = try await APIService.shared.fetchVersions()
                let serverRecyclingVersion = serverVersions["recycling"] ?? currentRecyclingVersion
                let serverDisplayVersion = serverVersions["display"] ?? currentDisplayVersion
                
                var needsReload = false
                
                if serverRecyclingVersion > currentRecyclingVersion {
                    print("⬇️ Downloading new recycling DB (v\(serverRecyclingVersion))...")
                    try await self.downloadAndSwap(dbName: "recycling", newVersion: serverRecyclingVersion)
                    needsReload = true
                }
                
                if serverDisplayVersion > currentDisplayVersion {
                    print("⬇️ Downloading new display DB (v\(serverDisplayVersion))...")
                    try await self.downloadAndSwap(dbName: "display", newVersion: serverDisplayVersion)
                    needsReload = true
                }
                
                if needsReload {
                    print("♻️ Reconnecting to updated databases...")
                    await self.reconnectAndReload(newRecycling: serverRecyclingVersion, newDisplay: serverDisplayVersion)
                } else {
                    print("✅ Local databases are up to date.")
                }
                
            } catch {
                print("❌ Sync failed: \(error)")
            }
        }
    }
    
    private func downloadAndSwap(dbName: String, newVersion: Int) async throws {
        let fileManager = FileManager.default
        guard let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }
        
        // Save locally incorporating the version number as requested
        let newFileName = "\(dbName)_v\(newVersion).db"
        let destURL = appSupportURL.appendingPathComponent(newFileName)
        
        // Download the unversioned file from server and save to our versioned path
        try await APIService.shared.downloadDatabase(name: dbName, to: destURL)
        
        // Update local Anchor DB version tracking
        try await self.userMessageQueue?.write { db in
            try db.execute(sql: "UPDATE database_versions SET version_number = ? WHERE database_name = ?", arguments: [newVersion, dbName])
        }
    }
    
    private func reconnectAndReload(newRecycling: Int, newDisplay: Int) async {
        let fileManager = FileManager.default
        guard let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return }
        
        do {
            let recyclingDbName = "recycling_v\(newRecycling).db"
            let displayDbName = "display_v\(newDisplay).db"
            
            // Re-establish GRDB Queues
            self.recyclingQueue = try DatabaseQueue(path: appSupportURL.appendingPathComponent(recyclingDbName).path)
            self.displayQueue = try DatabaseQueue(path: appSupportURL.appendingPathComponent(displayDbName).path)
            
            let lang = UserDefaults.standard.string(forKey: "selectedLanguage") ?? "en"
            
            // Reload the UI Data
            await MainActor.run {
                self.loadHomeData(languageCode: lang)
            }
            print("✅ Successfully transitioned to new databases.")
        } catch {
            print("❌ Failed to reconnect to new databases: \(error)")
        }
    }
}
