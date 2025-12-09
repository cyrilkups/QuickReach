//
//  ChatViewModel.swift
//  QuickReach
//
//  Created on December 9, 2025.
//

import Foundation
import Combine

/// ViewModel for managing chat state and interactions
class ChatViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var messages: [QRMessage] = []
    @Published var connectedPeers: [Peer] = []
    @Published var currentMessageText: String = ""
    
    // MARK: - Dependencies
    private let multipeerManager = MultipeerManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties
    var myUsername: String {
        multipeerManager.myDisplayName
    }
    
    var connectedPeersCount: Int {
        connectedPeers.filter { $0.isConnected }.count
    }
    
    var isConnected: Bool {
        connectedPeersCount > 0
    }
    
    var canSendMessage: Bool {
        !currentMessageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        currentMessageText.count <= multipeerManager.maxMessageLength
    }
    
    var connectionStatusText: String {
        if connectedPeersCount == 0 {
            return "No peers connected"
        } else if connectedPeersCount == 1 {
            return "1 nearby peer connected"
        } else {
            return "\(connectedPeersCount) nearby peers connected"
        }
    }
    
    // MARK: - Initialization
    init() {
        setupBindings()
        multipeerManager.startNetworking()
    }
    
    // MARK: - Private Methods
    private func setupBindings() {
        // Subscribe to connected peers updates
        multipeerManager.$connectedPeers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peers in
                self?.connectedPeers = peers
            }
            .store(in: &cancellables)
        
        // Subscribe to received messages
        multipeerManager.$receivedMessages
            .receive(on: DispatchQueue.main)
            .sink { [weak self] receivedMessages in
                guard let self = self else { return }
                
                // Merge received messages with sent messages
                for message in receivedMessages {
                    if !self.messages.contains(where: { $0.id == message.id }) {
                        self.messages.append(message)
                    }
                }
                
                // Sort messages by timestamp
                self.messages.sort { $0.timestamp < $1.timestamp }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    
    /// Send the current message to all connected peers
    func sendMessage() {
        let trimmedText = currentMessageText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard canSendMessage else { return }
        
        let message = QRMessage(
            sender: myUsername,
            text: trimmedText,
            status: .sent
        )
        
        // Add to local messages immediately
        messages.append(message)
        
        // Send via multipeer
        multipeerManager.sendMessage(message)
        
        // Clear input
        currentMessageText = ""
    }
    
    /// Get messages sorted by timestamp
    func getSortedMessages() -> [QRMessage] {
        messages.sorted { $0.timestamp < $1.timestamp }
    }
    
    /// Check if a message was sent by the current user
    func isMyMessage(_ message: QRMessage) -> Bool {
        message.sender == myUsername
    }
    
    /// Stop networking when view disappears
    func stopNetworking() {
        multipeerManager.stopNetworking()
    }
    
    /// Resume networking when view appears
    func resumeNetworking() {
        multipeerManager.startNetworking()
    }
}
