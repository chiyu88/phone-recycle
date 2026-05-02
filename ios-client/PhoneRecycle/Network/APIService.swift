import Foundation

struct VersionResponse: Codable {
    let success: Bool
    let versions: [DbVersionInfo]
}

struct DbVersionInfo: Codable {
    let database_name: String
    let version_number: Int
}

class APIService {
    static let shared = APIService()
    
    // For local prototype, we use localhost. In a real app, this would be your production URL.
    // NOTE: On iOS Simulator, 127.0.0.1 maps to the host Mac.
    let baseURL = "http://127.0.0.1:3000/api"
    
    func fetchVersions() async throws -> [String: Int] {
        guard let url = URL(string: "\(baseURL)/versions") else { throw URLError(.badURL) }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(VersionResponse.self, from: data)
        
        var versionMap: [String: Int] = [:]
        for v in response.versions {
            versionMap[v.database_name] = v.version_number
        }
        
        return versionMap
    }
    
    func downloadDatabase(name: String, to destinationURL: URL) async throws {
        // The server serves the unversioned file directly.
        let filename = "\(name).db"
        guard let url = URL(string: "\(baseURL)/download/\(filename)") else { throw URLError(.badURL) }
        
        let (tempURL, response) = try await URLSession.shared.download(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        // Ensure atomic replacement at destination
        if FileManager.default.fileExists(atPath: destinationURL.path) {
            try FileManager.default.removeItem(at: destinationURL)
        }
        try FileManager.default.moveItem(at: tempURL, to: destinationURL)
    }
}
