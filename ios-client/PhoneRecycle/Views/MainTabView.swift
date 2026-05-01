import SwiftUI
struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var showingSearch = false

    init() {
        // Hide standard tab bar background to use our native-material custom floating one
        UITabBar.appearance().isHidden = true

        // Configure native navigation bar for "Liquid Glass" look
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterial)
        appearance.backgroundColor = UIColor.white.withAlphaComponent(0.8)
        appearance.titleTextAttributes = [.foregroundColor: UIColor(Color(hex: "176968")), .font: UIFont.systemFont(ofSize: 17, weight: .bold)]

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // Native TabView handles the actual view routing and state
                TabView(selection: $selectedTab) {
                    HomeView()
                        .tag(0)

                    RecycleOrderView()
                        .tag(1)

                    SettingsView()
                        .tag(2)
                }

                // Custom Floating Tab Bar overlay using Native Material
                HStack(spacing: 0) {
                    HStack {
                        // Main Navigation Pill
                        TabBarButton(icon: "arrow.3.trianglepath", labelKey: "home", isSelected: selectedTab == 0) {
                            selectedTab = 0
                        }
                        TabBarButton(icon: "shippingbox", labelKey: "orders", isSelected: selectedTab == 1) {
                            selectedTab = 1
                        }
                        TabBarButton(icon: "gearshape", labelKey: "settings", isSelected: selectedTab == 2) {
                            selectedTab = 2
                        }
                    }
                    .padding(8)
                    .background(
                        Color(UIColor.systemBackground).opacity(0.8)
                            .background(.ultraThinMaterial)
                    )
                    .clipShape(Capsule())
                    .shadow(color: Color.black.opacity(0.05), radius: 10, y: 5)
                    .overlay(Capsule().stroke(Color.black.opacity(0.05), lineWidth: 1))
                    
                    Spacer() // Pushes the pill to the left and search to the right
                    
                    // Floating Search Button
                    Button(action: {
                        // Action for Search
                        showingSearch = true
                    }) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(Color(hex: "586062"))
                            .frame(width: 64, height: 64)
                            .background(
                                Color(UIColor.systemBackground).opacity(0.8)
                                    .background(.ultraThinMaterial)
                            )
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.05), radius: 10, y: 5)
                            .overlay(Circle().stroke(Color.black.opacity(0.05), lineWidth: 1))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 10)
            }
            .fullScreenCover(isPresented: $showingSearch) {
                ProductSearchView()
            }
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}

struct TabBarButton: View {
    @EnvironmentObject var locManager: LocalizationManager
    let icon: String
    let labelKey: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            // Fallback to non-fill for arrow symbol, fill for others when selected
            Image(systemName: isSelected && icon != "arrow.3.trianglepath" ? icon + ".fill" : icon)
                .font(.system(size: 24))
                .foregroundColor(isSelected ? .white : Color(hex: "586062"))
                .frame(width: 48, height: 48)
                .background(isSelected ? Color(hex: "005e5d") : Color.clear)
                .clipShape(Circle())
        }
        .frame(width: 60)
        .accessibilityLabel(locManager.t(labelKey))
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
    }
}
