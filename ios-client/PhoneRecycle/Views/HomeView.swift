import SwiftUI

struct HomeView: View {
    @EnvironmentObject var dbManager: DatabaseManager
    @EnvironmentObject var locManager: LocalizationManager
    @AppStorage("selectedLanguage") private var selectedLanguage = "en"
    
    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "F8F9FA").ignoresSafeArea()
            
            if !dbManager.isDatabaseReady {
                ProgressView(locManager.t("loading_db"))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 20) {
                        Spacer().frame(height: 60) // Header offset
                        
                        // Bulletin Carousel
                        if let firstBulletin = dbManager.bulletins.first, let content = firstBulletin.content {
                            BulletinTickerView(content: content)
                        }
                        
                        // Banner Carousel
                        if let firstBanner = dbManager.banners.first {
                            BannerCarouselView(banner: firstBanner)
                        }
                        
                        // Company Info Card
                        if let companyInfo = dbManager.companyInfo {
                            CompanyInfoCardView(companyInfo: companyInfo)
                        }
                        
                        // Brand Grid
                        BrandGridView(brands: dbManager.brands, languageCode: selectedLanguage)
                        
                        Spacer().frame(height: 100) // TabBar offset
                    }
                    .padding(.horizontal, 20)
                }
            }
            
            // Top App Bar
            HeaderView()
        }
    }
}

// MARK: - Subviews

struct HeaderView: View {
    @State private var showingChat = false

    var body: some View {
        HStack {
            HStack(spacing: 12) {
                Image(systemName: "leaf.fill")
                    .foregroundColor(Color(hex: "005e5d"))
                    .frame(width: 40, height: 40)
                    .background(Color(hex: "a7efed"))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.black.opacity(0.1), lineWidth: 1))
                
                Text("RecycleHub")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "176968"))
            }
            Spacer()
            Button(action: { showingChat = true }) {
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
        .fullScreenCover(isPresented: $showingChat) {
            ChatView()
        }
    }
}

struct BulletinTickerView: View {
    let content: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "megaphone.fill")
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "005e5d"))
            
            Text(content)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color(hex: "005e5d"))
                .lineLimit(1)
            
            Spacer()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color(hex: "005e5d").opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(hex: "a7efed"), lineWidth: 1)
        )
    }
}

struct BannerCarouselView: View {
    let banner: Banner
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Placeholder for Image (Would normally decode base64 from banner.imageBase64)
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.black.opacity(0.6), Color.clear]),
                        startPoint: .bottom,
                        endPoint: .center
                    )
                )
                .background(
                    Color(hex: "176968").opacity(0.8)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(banner.title ?? "")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Real-time B2B commodity tracking and logistics.") // Subtitle placeholder
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.8))
                
                HStack(spacing: 4) {
                    Capsule().frame(width: 24, height: 4).foregroundColor(.white)
                    Circle().frame(width: 4, height: 4).foregroundColor(.white.opacity(0.4))
                    Circle().frame(width: 4, height: 4).foregroundColor(.white.opacity(0.4))
                }
                .padding(.top, 8)
            }
            .padding(20)
        }
        .aspectRatio(16/9, contentMode: .fill)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}
struct CompanyInfoCardView: View {
    @EnvironmentObject var locManager: LocalizationManager
    let companyInfo: CompanyInfo

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(locManager.t("company_name"))
                        .font(.system(size: 18, weight: .bold))
                    Text(locManager.t("partner_info"))
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text(locManager.t("verified"))
                    .font(.system(size: 10, weight: .bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(hex: "a7efed"))
                    .foregroundColor(Color(hex: "00201f"))
                    .cornerRadius(20)
            }
            
            VStack(spacing: 12) {
                InfoRow(icon: "phone.fill", text: companyInfo.contactPhone ?? "", actionIcon: "phone.badge.plus")
                InfoRow(icon: "bubble.left.fill", text: companyInfo.imAccountId ?? "", actionIcon: "doc.on.doc")
                InfoRow(icon: "location.fill", text: companyInfo.address ?? "", actionIcon: "doc.on.doc")
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.black.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.03), radius: 15, x: 0, y: 5)
    }
}

struct InfoRow: View {
    let icon: String
    let text: String
    let actionIcon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(Color(hex: "005e5d"))
                .frame(width: 20)
            Text(text)
                .font(.system(size: 15))
            Spacer()
            Button(action: {}) {
                Image(systemName: actionIcon)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "005e5d"))
            }
        }
        .padding(12)
        .background(Color(hex: "f8f9fa"))
        .cornerRadius(12)
    }
}

struct BrandGridView: View {
    @EnvironmentObject var locManager: LocalizationManager
    let brands: [Brand]
    let languageCode: String
    
    let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(locManager.t("certified_channels"))
                    .font(.system(size: 18, weight: .bold))
                Spacer()
                Text(locManager.t("view_all"))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(hex: "176968"))
            }
            
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(brands) { brand in
                    NavigationLink(destination: ProductDetailsView(brand: brand)) {
                        VStack(spacing: 8) {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 64, height: 64)
                                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                                .overlay(
                                    // In a real app, use AsyncImage with brand.logoUrl
                                    Image(systemName: "applelogo") // Placeholder
                                        .font(.title2)
                                        .foregroundColor(.secondary)
                                )
                            
                            Text(brand.localizedName(for: languageCode))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView().environmentObject(DatabaseManager.shared)
    }
}
