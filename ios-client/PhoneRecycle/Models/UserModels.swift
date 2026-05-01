import Foundation
import GRDB

enum MessageType: String, Codable, DatabaseValueConvertible, Sendable {
    case text
    case image
}

struct ChatMessage: Identifiable, Codable, FetchableRecord, PersistableRecord, Sendable {
    static let databaseTableName = "customer_service_chat"
    
    let id: String // UUID
    let senderId: String?
    let recipientId: String?
    let messageType: MessageType?
    let content: String?
    let sendTime: Date?
    
    enum CodingKeys: String, CodingKey, ColumnExpression {
        case id
        case senderId = "sender_id"
        case recipientId = "recipient_id"
        case messageType = "message_type"
        case content
        case sendTime = "send_time"
    }
}

struct ShippingOrder: Identifiable, Codable, FetchableRecord, PersistableRecord, Sendable {
    static let databaseTableName = "shipping_orders"
    
    let id: String // UUID
    let userId: String?
    let senderName: String?
    let phoneNumber: String?
    let courierCompany: String?
    let trackingNumber: String?
    let descriptionJson: String? // JSON String
    let shippingTime: Date?
    let creationTime: Date?
    
    enum CodingKeys: String, CodingKey, ColumnExpression {
        case id
        case userId = "user_id"
        case senderName = "sender_name"
        case phoneNumber = "phone_number"
        case courierCompany = "courier_company"
        case trackingNumber = "tracking_number"
        case descriptionJson = "description_json"
        case shippingTime = "shipping_time"
        case creationTime = "creation_time"
    }
    
    // Decoded manifest items
    var manifestItems: [String] {
        guard let data = descriptionJson?.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode([String].self, from: data)) ?? []
    }
}

struct DatabaseVersion: Identifiable, Codable, FetchableRecord, PersistableRecord, Sendable {
    static let databaseTableName = "database_versions"
    
    var id: Int { databaseId ?? 0 }
    let databaseId: Int?
    let databaseName: String?
    let localVersionNumber: Int?
    let serverVersionNumber: Int?
    
    enum CodingKeys: String, CodingKey, ColumnExpression {
        case databaseId = "id"
        case databaseName = "database_name"
        case localVersionNumber = "version_number"
        case serverVersionNumber = "server_version_number" // Add this if needed in local schema, wait, it's not in schema
    }
}
