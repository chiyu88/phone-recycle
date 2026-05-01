import SwiftUI
import GRDB

struct ProductDetailsView: View {
    let brand: Brand
    @EnvironmentObject var dbManager: DatabaseManager
    @State private var searchText = ""
    @State private var phoneDetails: [PhoneDetail] = []
    
    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "F8F9FA").ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Search Bar
                    SearchBarView(text: $searchText)
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                    
                    // Results Grid
                    if phoneDetails.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "tray.search")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary.opacity(0.5))
                            Text("No models found for this brand")
                                .font(.system(size: 15))
                                .foregroundColor(.secondary)
                        }
                        .frame(maxHeight: .infinity)
                        .padding(.top, 100)
                    } else {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            ForEach(filteredDetails) { detail in
                                ProductQuoteCard(detail: detail)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer().frame(height: 32)
                }
            }
        }
        .navigationTitle(brand.nameEn ?? "Products")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {}) {
                    Image(systemName: "headphones")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color(hex: "004444"))
                }
            }
        }
        .onAppear {
            loadDetails()
        }
    }
    
    var filteredDetails: [PhoneDetail] {
        if searchText.isEmpty {
            return phoneDetails
        } else {
            return phoneDetails.filter { ($0.modelName ?? "").localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    private func loadDetails() {
        Task {
            do {
                if let queue = dbManager.recyclingQueue {
                    let fetched = try await queue.read { db in
                        try PhoneDetail
                            .filter(Column("brand_id") == brand.id)
                            .order(Column("sort_number"))
                            .fetchAll(db)
                    }
                    self.phoneDetails = fetched
                }
            } catch {
                print("❌ Failed to load phone details: \(error)")
            }
        }
    }
}

// MARK: - Subviews

struct SearchBarView: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(Color(hex: "6f7978"))
            
            TextField("Search models...", text: $text)
                .font(.system(size: 15))
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 48)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 10, y: 5)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.black.opacity(0.05), lineWidth: 1))
    }
}

struct ProductQuoteCard: View {
    let detail: PhoneDetail
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Image Area
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(hex: "F8F9FA"))
                
                // Placeholder for phone image
                Image(systemName: "iphone")
                    .font(.system(size: 40))
                    .foregroundColor(Color(hex: "005e5d").opacity(0.3))
            }
            .aspectRatio(1, contentMode: .fit)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(detail.modelName ?? "Unknown Model")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color(hex: "191c1d"))
                    .lineLimit(1)
                
                // Tags
                HStack(spacing: 4) {
                    TagView(text: "High Yield", color: Color(hex: "a7efed"))
                    TagView(text: "Tier 1", color: Color(hex: "dae1e3"))
                }
            }
            
            Divider().opacity(0.5)
            
            // Quotes
            VStack(alignment: .leading, spacing: 4) {
                let quotes = detail.quotations
                ForEach(quotes.sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                    HStack {
                        Text(key)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(value)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color(hex: "004444"))
                    }
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, y: 4)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.black.opacity(0.05), lineWidth: 1))
    }
}

struct TagView: View {
    let text: String
    let color: Color
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 8, weight: .bold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color)
            .foregroundColor(Color(hex: "161d1f"))
            .cornerRadius(4)
    }
}
