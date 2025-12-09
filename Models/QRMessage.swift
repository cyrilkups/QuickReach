//
//  QRMessage.swift
//  QuickReach
//
//  Created on December 9, 2025.
//

import Foundation

/// Message delivery status
enum MessageStatus: String, Codable {
    case sent
    case delivered
    case failed
}

/// Represents a message in the QuickReach system
struct QRMessage: Codable, Identifiable, Equatable {
    let id: UUID
    let sender: String
    let text: String
    let timestamp: Date
    var status: MessageStatus
    
    init(id: UUID = UUID(), sender: String, text: String, timestamp: Date = Date(), status: MessageStatus = .sent) {
        self.id = id
        self.sender = sender
        self.text = text
        self.timestamp = timestamp
        self.status = status
    }
    
    /// Check if this message was sent by the current user
    func isSentByMe(myUsername: String) -> Bool {
        sender == myUsername
    }
    
    /// Formatted timestamp for display
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: timestamp)
    }
}
