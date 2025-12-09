//
//  ConnectionBar.swift
//  QuickReach
//
//  Created on December 9, 2025.
//

import SwiftUI

/// Connection status bar showing username and connection state
struct ConnectionBar: View {
    let username: String
    let isConnected: Bool
    let statusText: String
    
    var body: some View {
        VStack(spacing: 8) {
            // Username with connection indicator
            HStack(spacing: 8) {
                Circle()
                    .fill(isConnected ? Color.green : Color.gray)
                    .frame(width: 8, height: 8)
                
                Text(username)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            // Connection status text
            HStack {
                Text(statusText)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
        }
        .padding()
        .background(Color(UIColor.systemBackground))
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    VStack(spacing: 0) {
        ConnectionBar(
            username: "iPhone 15 Pro",
            isConnected: true,
            statusText: "3 nearby peers connected"
        )
        
        Spacer()
        
        ConnectionBar(
            username: "iPhone 15 Pro",
            isConnected: false,
            statusText: "No peers connected"
        )
    }
}
