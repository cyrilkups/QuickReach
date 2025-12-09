//
//  PeerListView.swift
//  QuickReach
//
//  Created on December 9, 2025.
//

import SwiftUI
import MultipeerConnectivity

/// View displaying the list of discovered and connected peers
struct PeerListView: View {
    @ObservedObject var viewModel: ChatViewModel
    
    var body: some View {
        List {
            if viewModel.connectedPeers.isEmpty {
                ContentUnavailableView(
                    "No Peers Found",
                    systemImage: "antenna.radiowaves.left.and.right.slash",
                    description: Text("Looking for nearby devices...")
                )
            } else {
                ForEach(viewModel.connectedPeers) { peer in
                    PeerRow(peer: peer)
                        .transition(.slide)
                }
            }
        }
        .navigationTitle("Nearby Peers")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Individual peer row component
struct PeerRow: View {
    let peer: Peer
    
    var body: some View {
        HStack {
            // Connection status indicator
            Circle()
                .fill(statusColor)
                .frame(width: 12, height: 12)
            
            // Peer name
            VStack(alignment: .leading, spacing: 2) {
                Text(peer.displayName)
                    .font(.body)
                
                Text(statusText)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Status icon
            Image(systemName: statusIcon)
                .foregroundColor(statusColor)
        }
        .padding(.vertical, 4)
    }
    
    private var statusColor: Color {
        switch peer.connectionState {
        case .connected:
            return .green
        case .connecting:
            return .orange
        case .notConnected:
            return .gray
        @unknown default:
            return .gray
        }
    }
    
    private var statusText: String {
        switch peer.connectionState {
        case .connected:
            return "Connected"
        case .connecting:
            return "Connecting..."
        case .notConnected:
            return "Not Connected"
        @unknown default:
            return "Unknown"
        }
    }
    
    private var statusIcon: String {
        switch peer.connectionState {
        case .connected:
            return "checkmark.circle.fill"
        case .connecting:
            return "arrow.triangle.2.circlepath"
        case .notConnected:
            return "circle"
        @unknown default:
            return "circle"
        }
    }
}

#Preview {
    NavigationView {
        PeerListView(viewModel: ChatViewModel())
    }
}
