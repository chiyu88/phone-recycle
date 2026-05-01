import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var dbManager: DatabaseManager
    @EnvironmentObject var locManager: LocalizationManager
    @AppStorage("selectedLanguage") private var selectedLanguage = "en"
    @State private var showingLanguagePicker = false
    
    private let languages = [
        ("en", "English (US)"),
        ("fr", "Français"),
        ("zh", "简体中文")
    ]
    
    private var currentLanguageName: String {
        languages.first(where: { $0.0 == selectedLanguage })?.1 ?? "English (US)"
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "F8F9FA").ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    Spacer().frame(height: 60) // Header offset
                    
                    // Profile Panel
                    ProfileCardView()
                    
                    // Company Info
                    CompanyCardView()
                    
                    // App Settings
                    AppPreferencesView(
                        selectedLanguage: selectedLanguage,
                        currentLanguageName: currentLanguageName,
                        onLanguageTap: { showingLanguagePicker = true }
                    )
                    
                    // Footer
                    Text("RecycleHub B2B v2.4.12 • Enterprise Edition")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary.opacity(0.6))
                        .padding(.top, 16)
                        
                    Spacer().frame(height: 100) // TabBar offset
                }
                .padding(.horizontal, 20)
            }
            
            // Top App Bar
            SettingsHeaderView()
        }
        .confirmationDialog(locManager.t("select_language"), isPresented: $showingLanguagePicker, titleVisibility: .visible) {
            ForEach(languages, id: \.0) { lang in
                Button(lang.1) {
                    selectedLanguage = lang.0
                    dbManager.loadHomeData(languageCode: lang.0)
                }
            }
            Button(locManager.t("cancel"), role: .cancel) {}
        }
    }
}

// MARK: - Subviews

struct SettingsHeaderView: View {
    var body: some View {
        HStack {
            HStack(spacing: 12) {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .foregroundColor(Color(hex: "005e5d"))
                    .frame(width: 40, height: 40)
                    .background(Color.white)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.black.opacity(0.1), lineWidth: 1))
                
                Text("RecycleHub")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "176968"))
            }
            Spacer()
            Button(action: {}) {
                Image(systemName: "headphones")
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "004444"))
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white.opacity(0.5)))
            }
        }
        .padding(.horizontal, 20)
        .frame(height: 60)
        .background(
            Color.white.opacity(0.8)
                .background(.ultraThinMaterial)
        )
        .overlay(
            VStack {
                Spacer()
                Divider().opacity(0.5)
            }
        )
    }
}

struct ProfileCardView: View {
    @EnvironmentObject var locManager: LocalizationManager
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Marcus Thorne")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Color(hex: "004444"))
                Text(locManager.t("partner_info"))
                    .font(.system(size: 15))
                    .foregroundColor(Color(hex: "3f4948"))
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text(locManager.t("profile"))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(hex: "5d6466"))
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Image(systemName: "person.text.rectangle")
                            .font(.system(size: 16))
                        Text("ID: B2B-99821-X")
                    }
                    HStack(spacing: 8) {
                        Image(systemName: "envelope")
                            .font(.system(size: 16))
                        Text("m.thorne@eco-logistics.corp")
                    }
                }
                .font(.system(size: 15))
                .foregroundColor(Color(hex: "3f4948"))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 15, x: 0, y: 5)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.black.opacity(0.05), lineWidth: 1))
    }
}

struct CompanyCardView: View {
    @EnvironmentObject var locManager: LocalizationManager
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(locManager.t("company"))
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color(hex: "5d6466"))
                .padding(.leading, 4)
            
            VStack(spacing: 0) {
                ZStack(alignment: .bottomLeading) {
                    Rectangle()
                        .fill(Color(hex: "176968").opacity(0.8))
                        .frame(height: 120)
                    
                    LinearGradient(colors: [.black.opacity(0.6), .clear], startPoint: .bottom, endPoint: .top)
                    
                    Text(locManager.t("about_recyclehub"))
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .padding(16)
                }
                
                VStack(alignment: .leading, spacing: 16) {
                    Text(locManager.t("mission_statement_desc"))
                        .font(.system(size: 15))
                        .foregroundColor(Color(hex: "3f4948"))
                    
                    Button(action: {}) {
                        HStack(spacing: 4) {
                            Text(locManager.t("mission_statement"))
                                .font(.system(size: 15, weight: .semibold))
                            Image(systemName: "arrow.right")
                        }
                        .foregroundColor(Color(hex: "004444"))
                    }
                }
                .padding(20)
            }
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.03), radius: 15, x: 0, y: 5)
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.black.opacity(0.05), lineWidth: 1))
        }
    }
}

struct AppPreferencesView: View {
    @EnvironmentObject var locManager: LocalizationManager
    let selectedLanguage: String
    let currentLanguageName: String
    let onLanguageTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(locManager.t("app_preferences"))
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color(hex: "5d6466"))
                .padding(.leading, 4)
            
            VStack(spacing: 0) {
                SettingsRow(icon: "globe", title: locManager.t("language"), value: currentLanguageName, action: onLanguageTap)
                Divider().padding(.leading, 56)
                SettingsRow(icon: "bell.fill", title: locManager.t("notifications"), value: locManager.t("enabled")) {}
                Divider().padding(.leading, 56)
                SettingsRow(icon: "lock.shield.fill", title: locManager.t("privacy_security"), value: "") {}
            }
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.03), radius: 15, x: 0, y: 5)
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.black.opacity(0.05), lineWidth: 1))
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let value: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(hex: "e6f4f1"))
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .foregroundColor(Color(hex: "005e5d"))
                        .font(.system(size: 18))
                }
                
                Text(title)
                    .font(.system(size: 17))
                    .foregroundColor(Color(hex: "191c1d"))
                
                Spacer()
                
                HStack(spacing: 8) {
                    if !value.isEmpty {
                        Text(value)
                            .font(.system(size: 15))
                            .foregroundColor(Color(hex: "5d6466"))
                    }
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(hex: "c1c8ca"))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
