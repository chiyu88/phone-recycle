import Foundation
import GRDB

nonisolated struct Banner: Identifiable, Codable, FetchableRecord, TableRecord, Sendable {
    static let databaseTableName = "banners"
    
    let id: Int
    let languageCode: String?
    let title: String?
    let imageBase64: String?
    let sortNumber: Int?
    
    enum CodingKeys: String, CodingKey, ColumnExpression {
        case id
        case languageCode = "language_code"
        case title
        case imageBase64 = "image_base64"
        case sortNumber = "sort_number"
    }
}

nonisolated struct CompanyInfo: Identifiable, Codable, FetchableRecord, TableRecord, Sendable {
    static let databaseTableName = "company_info"
    
    let id: Int
    let languageCode: String?
    let contactPhone: String?
    let imAccountId: String?
    let address: String?
    
    enum CodingKeys: String, CodingKey, ColumnExpression {
        case id
        case languageCode = "language_code"
        case contactPhone = "contact_phone"
        case imAccountId = "im_account_id"
        case address
    }
}

nonisolated struct Bulletin: Identifiable, Codable, FetchableRecord, TableRecord, Sendable {
    static let databaseTableName = "bulletins"
    
    let id: Int
    let languageCode: String?
    let content: String?
    let sortNumber: Int?
    
    enum CodingKeys: String, CodingKey, ColumnExpression {
        case id
        case languageCode = "language_code"
        case content
        case sortNumber = "sort_number"
    }
}

struct RecyclingGuideline: Identifiable, Codable, FetchableRecord, TableRecord, Sendable {
    static let databaseTableName = "recycling_guidelines"
    
    let id: Int
    let languageCode: String?
    let richTextContent: String?
    
    enum CodingKeys: String, CodingKey, ColumnExpression {
        case id
        case languageCode = "language_code"
        case richTextContent = "rich_text_content"
    }
}
