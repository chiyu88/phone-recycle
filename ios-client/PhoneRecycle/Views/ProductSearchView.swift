import SwiftUI

struct ProductSearchView: View {
    @EnvironmentObject var dbManager: DatabaseManager
    @EnvironmentObject var locManager: LocalizationManager
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    @State private var results: [PhoneDetail] = []
    @State private var isSearching = false
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color(hex: "F8F9FA").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search Header
                    VStack(spacing: 16) {
                        HStack {
                            Text(locManager.t("search_placeholder"))
                                .font(.system(size: 24, weight: .bold))
                            Spacer()
                            Button(action: { dismiss() }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.secondary.opacity(0.5))
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        SearchBarView(text: $searchText)
                            .padding(.horizontal, 20)
                            .onChange(of: searchText) { oldValue, newValue in
                                performSearch(query: newValue)
                            }
                    }
                    .padding(.vertical, 20)
                    .background(Color.white)
                    
                    ScrollView {
                        if results.isEmpty && !searchText.isEmpty {
                            VStack(spacing: 20) {
                                Image(systemName: "magnifyingglass.circle")
                                    .font(.system(size: 64))
                                    .foregroundColor(.secondary.opacity(0.3))
                                Text("No results for \"\(searchText)\"")
                                    .font(.system(size: 17, weight: .medium))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.top, 100)
                        } else if searchText.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 40))
                                    .foregroundColor(Color(hex: "005e5d").opacity(0.3))
                                Text("Enter a model name to find recycling prices")
                                    .font(.system(size: 15))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.top, 100)
                        } else {
                            LazyVStack(spacing: 16) {
                                ForEach(results) { detail in
                                    ProductQuoteCard(detail: detail)
                                        .padding(.horizontal, 20)
                                }
                            }
                            .padding(.vertical, 20)
                        }
                    }
                }
            }
        }
    }
    
    private func performSearch(query: String) {
        Task {
            isSearching = true
            let searchResults = await dbManager.searchProducts(query: query)
            withAnimation {
                self.results = searchResults
                isSearching = false
            }
        }
    }
}

struct ProductSearchView_Previews: PreviewProvider {
    static var previews: some View {
        ProductSearchView()
            .environmentObject(DatabaseManager.shared)
            .environmentObject(LocalizationManager.shared)
    }
}
