import Foundation
import SwiftUI
import Combine

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [CustomerServiceMessage] = []
    @Published var isPolling = false
    
    let userId: String
    private var pollTask: Task<Void, Never>?
    
    init() {
        if let storedId = UserDefaults.standard.string(forKey: "userId") {
            self.userId = storedId
        } else {
            let newId = UUID().uuidString
            UserDefaults.standard.set(newId, forKey: "userId")
            self.userId = newId
        }
    }
    
    func startPolling() {
        guard !isPolling else { return }
        isPolling = true
        
        pollTask = Task {
            while !Task.isCancelled {
                do {
                    // Only fetch messages newer than our latest received message
                    let since = messages.last?.send_time
                    let newMessages = try await APIService.shared.pollChat(userId: userId, since: since)
                    
                    if !newMessages.isEmpty {
                        // Append the new messages and ensure chronological order
                        var updated = self.messages + newMessages
                        updated.sort { $0.send_time < $1.send_time }
                        self.messages = updated
                    }
                } catch {
                    print("Chat poll error: \(error)")
                }
                
                // Sleep for 3 seconds before polling again
                try? await Task.sleep(nanoseconds: 3_000_000_000)
            }
        }
    }
    
    func stopPolling() {
        pollTask?.cancel()
        pollTask = nil
        isPolling = false
    }
    
    func sendMessage(content: String) {
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let sentContent = content
        Task {
            do {
                _ = try await APIService.shared.sendChatMessage(senderId: userId, content: sentContent)
                // The polling task will automatically pick up the new message
            } catch {
                print("Failed to send message: \(error)")
            }
        }
    }
}
