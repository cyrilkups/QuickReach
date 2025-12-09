//
//  MultipeerManager.swift
//  QuickReach
//
//  Created on December 9, 2025.
//

import Foundation
import MultipeerConnectivity
import os.log

/// Singleton manager for handling all MultipeerConnectivity operations
class MultipeerManager: NSObject, ObservableObject {
    static let shared = MultipeerManager()
    
    // MARK: - Published Properties
    @Published var connectedPeers: [Peer] = []
    @Published var discoveredPeers: [Peer] = []
    @Published var receivedMessages: [QRMessage] = []
    
    // MARK: - MultipeerConnectivity Properties
    private let serviceType = "quickreach-msg"
    private var peerID: MCPeerID
    private var session: MCSession
    private var advertiser: MCNearbyServiceAdvertiser
    private var browser: MCNearbyServiceBrowser
    
    // MARK: - Configuration
    let maxMessageLength = 200
    private let maxRetries = 3
    private let logger = Logger(subsystem: "com.quickreach.app", category: "MultipeerManager")
    
    // MARK: - Initialization
    private override init() {
        // Create peer ID with device name
        let deviceName = UIDevice.current.name
        self.peerID = MCPeerID(displayName: deviceName)
        
        // Create session with encryption required
        self.session = MCSession(
            peer: peerID,
            securityIdentity: nil,
            encryptionPreference: .required
        )
        
        // Create advertiser
        self.advertiser = MCNearbyServiceAdvertiser(
            peer: peerID,
            discoveryInfo: nil,
            serviceType: serviceType
        )
        
        // Create browser
        self.browser = MCNearbyServiceBrowser(
            peer: peerID,
            serviceType: serviceType
        )
        
        super.init()
        
        // Set delegates
        session.delegate = self
        advertiser.delegate = self
        browser.delegate = self
        
        logger.info("MultipeerManager initialized with peer: \(deviceName)")
    }
    
    // MARK: - Public Methods
    
    /// Start advertising and browsing for peers
    func startNetworking() {
        advertiser.startAdvertisingPeer()
        browser.startBrowsingForPeers()
        logger.info("Started advertising and browsing for peers")
    }
    
    /// Stop advertising and browsing
    func stopNetworking() {
        advertiser.stopAdvertisingPeer()
        browser.stopBrowsingForPeers()
        session.disconnect()
        logger.info("Stopped networking")
    }
    
    /// Send a message to all connected peers
    func sendMessage(_ message: QRMessage) {
        guard !session.connectedPeers.isEmpty else {
            logger.warning("No connected peers to send message to")
            return
        }
        
        do {
            let data = try JSONEncoder().encode(message)
            logger.info("Encoded message: \(message.text) from \(message.sender)")
            
            try sendDataWithRetry(data, retryCount: 0)
        } catch {
            logger.error("Failed to encode message: \(error.localizedDescription)")
        }
    }
    
    /// Get the current user's display name
    var myDisplayName: String {
        peerID.displayName
    }
    
    // MARK: - Private Methods
    
    /// Send data with retry logic
    private func sendDataWithRetry(_ data: Data, retryCount: Int) throws {
        do {
            try session.send(data, toPeers: session.connectedPeers, with: .reliable)
            logger.info("Message sent successfully to \(self.session.connectedPeers.count) peer(s)")
        } catch {
            if retryCount < maxRetries {
                logger.warning("Send failed (attempt \(retryCount + 1)/\(self.maxRetries)), retrying...")
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    guard let self = self else { return }
                    try? self.sendDataWithRetry(data, retryCount: retryCount + 1)
                }
            } else {
                logger.error("Failed to send message after \(self.maxRetries) attempts: \(error.localizedDescription)")
                throw error
            }
        }
    }
    
    /// Update the list of connected peers
    private func updateConnectedPeers() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.connectedPeers = self.session.connectedPeers.map { peer in
                Peer(peerID: peer, connectionState: .connected)
            }
            self.logger.info("Connected peers updated: \(self.connectedPeers.count) peer(s)")
        }
    }
}

// MARK: - MCSessionDelegate
extension MultipeerManager: MCSessionDelegate {
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        logger.info("Peer \(peerID.displayName) changed state to: \(String(describing: state))")
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            switch state {
            case .connected:
                self.logger.info("✅ Peer connected: \(peerID.displayName)")
                self.updateConnectedPeers()
                
            case .connecting:
                self.logger.info("🔄 Peer connecting: \(peerID.displayName)")
                
            case .notConnected:
                self.logger.info("❌ Peer disconnected: \(peerID.displayName)")
                self.updateConnectedPeers()
                
                // Show disconnection message
                let disconnectMessage = QRMessage(
                    sender: "System",
                    text: "\(peerID.displayName) left the network",
                    status: .delivered
                )
                self.receivedMessages.append(disconnectMessage)
                
            @unknown default:
                self.logger.warning("Unknown session state")
            }
        }
    }
    
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        logger.info("📩 Received data from \(peerID.displayName), size: \(data.count) bytes")
        logger.info("Raw data: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
        
        do {
            var message = try JSONDecoder().decode(QRMessage.self, from: data)
            message.status = .delivered
            
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.receivedMessages.append(message)
                self.logger.info("✅ Message decoded and added: \(message.text)")
            }
        } catch {
            logger.error("Failed to decode message: \(error.localizedDescription)")
        }
    }
    
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {
        // Not used for this app
    }
    
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {
        // Not used for this app
    }
    
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {
        // Not used for this app
    }
}

// MARK: - MCNearbyServiceAdvertiserDelegate
extension MultipeerManager: MCNearbyServiceAdvertiserDelegate {
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        logger.info("📨 Received invitation from \(peerID.displayName)")
        
        // Auto-accept all invitations
        invitationHandler(true, session)
        logger.info("✅ Auto-accepted invitation from \(peerID.displayName)")
    }
    
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error) {
        logger.error("Failed to start advertising: \(error.localizedDescription)")
    }
}

// MARK: - MCNearbyServiceBrowserDelegate
extension MultipeerManager: MCNearbyServiceBrowserDelegate {
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        logger.info("🔍 Found peer: \(peerID.displayName)")
        
        // Auto-invite discovered peers
        browser.invitePeer(peerID, to: session, withContext: nil, timeout: 10)
        logger.info("📤 Sent invitation to \(peerID.displayName)")
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            let peer = Peer(peerID: peerID, connectionState: .connecting)
            if !self.discoveredPeers.contains(where: { $0.id == peer.id }) {
                self.discoveredPeers.append(peer)
            }
        }
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        logger.info("📡 Lost peer: \(peerID.displayName)")
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.discoveredPeers.removeAll { $0.id == peerID.displayName }
        }
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: Error) {
        logger.error("Failed to start browsing: \(error.localizedDescription)")
    }
}
