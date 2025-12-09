//
//  MessageBubble.swift
//  QuickReach
//
//  Created on December 9, 2025.
//

import SwiftUI

/// A message bubble component styled like iMessage
struct MessageBubble: View {
    let message: QRMessage
    let isFromMe: Bool
    
    var body: some View {
        HStack {
            if isFromMe {
                Spacer()
            }
            
            VStack(alignment: isFromMe ? .trailing : .leading, spacing: 4) {
                // Sender name (only for received messages)
                if !isFromMe {
                    Text(message.sender)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.leading, 12)
                }
                
                // Message bubble
                Text(message.text)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(isFromMe ? Color.blue : Color(hex: "#E5E5EA"))
                    .foregroundColor(isFromMe ? .white : .black)
                    .cornerRadius(18)
                
                // Timestamp and status
                HStack(spacing: 4) {
                    Text(message.formattedTime)
                        .font(.caption2)
                        .foregroundColor(.gray)
                    
                    if isFromMe {
                        statusIcon
                    }
                }
                .padding(.horizontal, 12)
            }
            
            if !isFromMe {
                Spacer()
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
    
    @ViewBuilder
    private var statusIcon: some View {
        switch message.status {
        case .sent:
            Image(systemName: "checkmark")
                .font(.caption2)
                .foregroundColor(.gray)
        case .delivered:
            Image(systemName: "checkmark.circle.fill")
                .font(.caption2)
                .foregroundColor(.blue)
        case .failed:
            Image(systemName: "exclamationmark.circle.fill")
                .font(.caption2)
                .foregroundColor(.red)
        }
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    VStack(spacing: 10) {
        MessageBubble(
            message: QRMessage(sender: "John", text: "Hey there!", status: .delivered),
            isFromMe: false
        )
        
        MessageBubble(
            message: QRMessage(sender: "Me", text: "Hello! How are you?", status: .sent),
            isFromMe: true
        )
    }
    .background(Color(hex: "#F7F7F7"))
}
