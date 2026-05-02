import Foundation

struct VersionResponse: Codable {
    let success: Bool
    let versions: [DbVersionInfo]
}

struct DbVersionInfo: Codable {
    let database_name: String
    let version_number: Int
}

struct OrderRequest: Codable {
    let senderName: String
    let phoneNumber: String
    let courierCompany: String
    let trackingNumber: String
    let deviceDetails: String
}

struct OrderResponse: Codable {
    let success: Bool
    let orderId: String?
    let error: String?
}

struct ChatMessageRequest: Codable {
    let senderId: String
    let recipientId: String?
    let messageType: String
    let content: String
}

struct ChatMessageResponse: Codable {
    let success: Bool
    let messageId: String?
    let error: String?
}

struct ChatPollResponse: Codable {
    let success: Bool
    let messages: [CustomerServiceMessage]?
    let error: String?
}

// Temporary struct matching the database row format
struct CustomerServiceMessage: Codable {
    let id: String
    let sender_id: String
    let recipient_id: String
    let message_type: String
    let content: String
    let send_time: String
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
    
    // MARK: - Shipping Orders
    
    func submitOrder(senderName: String, phone: String, courier: String, tracking: String, details: String) async throws -> String? {
        guard let url = URL(string: "\(baseURL)/orders") else { throw URLError(.badURL) }
        
        let requestObj = OrderRequest(senderName: senderName, phoneNumber: phone, courierCompany: courier, trackingNumber: tracking, deviceDetails: details)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestObj)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let result = try JSONDecoder().decode(OrderResponse.self, from: data)
        return result.orderId
    }
    
    // MARK: - Customer Service Chat
    
    func pollChat(userId: String, since: String? = nil) async throws -> [CustomerServiceMessage] {
        var urlString = "\(baseURL)/chat?userId=\(userId)"
        if let sinceTime = since {
            urlString += "&since=\(sinceTime.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
        }
        
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let result = try JSONDecoder().decode(ChatPollResponse.self, from: data)
        return result.messages ?? []
    }
    
    func sendChatMessage(senderId: String, content: String, messageType: String = "text") async throws -> String? {
        guard let url = URL(string: "\(baseURL)/chat") else { throw URLError(.badURL) }
        
        let requestObj = ChatMessageRequest(senderId: senderId, recipientId: "admin", messageType: messageType, content: content)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestObj)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let result = try JSONDecoder().decode(ChatMessageResponse.self, from: data)
        return result.messageId
    }
}
