//
//  ChatView.swift
//  QuickReach
//
//  Created on December 9, 2025.
//

import SwiftUI

/// Main chat interface with iMessage-style UI
struct ChatView: View {
    @StateObject private var viewModel = ChatViewModel()
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Connection status bar
                ConnectionBar(
                    username: viewModel.myUsername,
                    isConnected: viewModel.isConnected,
                    statusText: viewModel.connectionStatusText
                )
                
                // Messages list
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(viewModel.getSortedMessages()) { message in
                                MessageBubble(
                                    message: message,
                                    isFromMe: viewModel.isMyMessage(message)
                                )
                                .id(message.id)
                                .transition(.asymmetric(
                                    insertion: .scale.combined(with: .opacity),
                                    removal: .opacity
                                ))
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .background(Color(hex: "#F7F7F7"))
                    .onChange(of: viewModel.messages.count) { _, _ in
                        // Auto-scroll to latest message
                        if let lastMessage = viewModel.messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // Message input bar
                HStack(spacing: 12) {
                    TextField("Message", text: $viewModel.currentMessageText, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(1...4)
                        .focused($isInputFocused)
                        .onSubmit {
                            if viewModel.canSendMessage {
                                viewModel.sendMessage()
                            }
                        }
                    
                    Button(action: {
                        withAnimation {
                            viewModel.sendMessage()
                        }
                    }) {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(viewModel.canSendMessage ? .blue : .gray)
                    }
                    .disabled(!viewModel.canSendMessage)
                }
                .padding()
                .background(Color(UIColor.systemBackground))
                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: -1)
                
                // Character count indicator (when approaching limit)
                if viewModel.currentMessageText.count > 150 {
                    HStack {
                        Spacer()
                        Text("\(viewModel.currentMessageText.count)/200")
                            .font(.caption)
                            .foregroundColor(viewModel.currentMessageText.count > 200 ? .red : .secondary)
                            .padding(.horizontal)
                            .padding(.bottom, 4)
                    }
                    .background(Color(UIColor.systemBackground))
                }
            }
            .navigationTitle("QuickReach")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: PeerListView(viewModel: viewModel)) {
                        HStack(spacing: 4) {
                            Image(systemName: "person.2.fill")
                            Text("\(viewModel.connectedPeersCount)")
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.blue)
                    }
                }
            }
        }
        .onAppear {
            viewModel.resumeNetworking()
        }
    }
}

#Preview {
    ChatView()
}
