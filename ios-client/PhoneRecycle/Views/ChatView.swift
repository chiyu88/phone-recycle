import SwiftUI

struct ChatView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = ChatViewModel()
    @State private var inputText = ""
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "176968"))
                }
                Spacer()
                VStack {
                    Text("Customer Support")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color(hex: "176968"))
                    Text("Usually replies in a few minutes")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Spacer()
                // Placeholder to balance the chevron
                Image(systemName: "chevron.left").opacity(0)
            }
            .padding()
            .background(Color.white.ignoresSafeArea(edges: .top))
            .shadow(color: .black.opacity(0.05), radius: 5, y: 5)
            
            // Messages List
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.messages, id: \.id) { msg in
                            MessageBubble(message: msg, isCurrentUser: msg.sender_id == viewModel.userId)
                                .id(msg.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: viewModel.messages.count) { _ in
                    if let lastId = viewModel.messages.last?.id {
                        withAnimation {
                            proxy.scrollTo(lastId, anchor: .bottom)
                        }
                    }
                }
            }
            .background(Color(hex: "F8F9FA"))
            
            // Input Area
            HStack(spacing: 12) {
                TextField("Type a message...", text: $inputText)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .cornerRadius(20)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.black.opacity(0.1), lineWidth: 1))
                
                Button(action: {
                    viewModel.sendMessage(content: inputText)
                    inputText = ""
                }) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color(hex: "005e5d"))
                        .clipShape(Circle())
                }
                .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding()
            .background(Color.white.ignoresSafeArea(edges: .bottom))
            .shadow(color: .black.opacity(0.05), radius: 5, y: -5)
        }
        .onAppear {
            viewModel.startPolling()
        }
        .onDisappear {
            viewModel.stopPolling()
        }
    }
}

struct MessageBubble: View {
    let message: CustomerServiceMessage
    let isCurrentUser: Bool
    
    var body: some View {
        HStack {
            if isCurrentUser { Spacer() }
            
            Text(message.content)
                .font(.system(size: 15))
                .padding(12)
                .background(isCurrentUser ? Color(hex: "005e5d") : Color.white)
                .foregroundColor(isCurrentUser ? .white : Color(hex: "3f4948"))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
            
            if !isCurrentUser { Spacer() }
        }
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView()
    }
}
