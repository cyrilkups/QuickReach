//
//  PeerModel.swift
//  QuickReach
//
//  Created on December 9, 2025.
//

import Foundation
import MultipeerConnectivity

/// Represents a peer device in the network
struct Peer: Identifiable, Hashable {
    let id: String
    let displayName: String
    var connectionState: MCSessionState
    
    init(peerID: MCPeerID, connectionState: MCSessionState = .notConnected) {
        self.id = peerID.displayName
        self.displayName = peerID.displayName
        self.connectionState = connectionState
    }
    
    /// Hash based on id for proper Set/Dictionary operations
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    /// Equality based on id
    static func == (lhs: Peer, rhs: Peer) -> Bool {
        lhs.id == rhs.id
    }
    
    /// Convenience property for connection status
    var isConnected: Bool {
        connectionState == .connected
    }
}
