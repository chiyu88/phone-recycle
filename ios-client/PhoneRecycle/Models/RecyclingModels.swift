import Foundation
import GRDB

nonisolated struct Brand: Identifiable, Codable, FetchableRecord, TableRecord, Sendable {
    static let databaseTableName = "brands"
    
    let id: Int
    let logoUrl: String?
    let nameEn: String?
    let nameFr: String?
    let nameZh: String?
    let sortNumber: Int?
    
    enum CodingKeys: String, CodingKey, ColumnExpression {
        case id
        case logoUrl = "logo_url"
        case nameEn = "name_en"
        case nameFr = "name_fr"
        case nameZh = "name_zh"
        case sortNumber = "sort_number"
    }
    
    // Helper to get localized name
    func localizedName(for languageCode: String) -> String {
        switch languageCode {
        case "fr": return nameFr ?? ""
        case "zh": return nameZh ?? ""
        default: return nameEn ?? ""
        }
    }
}

nonisolated struct PhoneDetail: Identifiable, Codable, FetchableRecord, TableRecord, Sendable {
    static let databaseTableName = "phone_details"
    
    let id: Int
    let brandId: Int?
    let modelName: String?
    let previewImageUrl: String?
    let recyclingQuotation: String? // JSON String
    let sortNumber: Int?
    
    enum CodingKeys: String, CodingKey, ColumnExpression {
        case id
        case brandId = "brand_id"
        case modelName = "model_name"
        case previewImageUrl = "preview_image_url"
        case recyclingQuotation = "recycling_quotation"
        case sortNumber = "sort_number"
    }
    
    // Decoded quotation dictionary
    var quotations: [String: String] {
        guard let data = recyclingQuotation?.data(using: .utf8) else { return [:] }
        return (try? JSONSerialization.jsonObject(with: data) as? [String: String]) ?? [:]
    }
}
