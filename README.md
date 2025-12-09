# QuickReach

Offline peer-to-peer messaging app using Apple's MultipeerConnectivity for nearby iOS/macOS devices.

## Features

- **Auto Discovery** - Automatically finds and connects to nearby devices
- **Offline Messaging** - No internet or WiFi required
- **Broadcast & Private Chat** - Send to all peers or chat one-on-one
- **Modern UI** - iMessage-style interface with animations
- **Quick Actions** - Send photos, location, voice messages
- **Auto-Reconnect** - Automatically reconnects when peers rejoin

## Requirements

- iOS 14.0+ or macOS 11.0+
- Xcode 12.0+
- **Physical devices required** - MultipeerConnectivity has limited simulator support
- Failure marked with `.failed` status
- Logs all retry attempts for debugging

**Message Status Tracking:**

- `.sent` - Local message created and sent
- `.delivered` - Received confirmation (displayed to remote peers)
- `.failed` - Send failed after max retries

### Concurrency & State Management

**Combine Framework:**

- `@Published` properties for reactive updates
- `MultipeerManager.$connectedPeers` → `ChatViewModel.connectedPeers`
- `MultipeerManager.$receivedMessages` → Merged with local messages
- Automatic UI updates via `@StateObject` and `@ObservedObject`

**Thread Safety:**

```swift
DispatchQueue.main.async { [weak self] in
    // Update @Published properties on main thread
}
```

- All UI updates dispatched to main queue
- Weak self references prevent retain cycles
- Session delegate callbacks handled on background threads

### SwiftUI Architecture

## Building & Running

### Xcode

1. Open `QuickReach.xcodeproj`
2. Select device/simulator
3. Press `Cmd + R`

### Command Line

```bash
cd QuickReach/QuickReach
xcodebuild -project QuickReach.xcodeproj -scheme QuickReach \
  -destination 'platform=iOS Simulator,name=iPhone 16e' build
```

## Testing on Physical Devices

1. Connect iPhone via USB
2. Select iPhone in Xcode
3. Trust developer certificate on device
4. Build and run

**Important:** Use physical devices for full MultipeerConnectivity functionality.

## How to Use

1. **Launch** - Keyboard auto-focuses for instant typing
2. **Discover** - Tap radar icon (top-left) to see nearby devices
3. **Message Mode** - Tap "All/1:1" button to switch between:
   - Broadcast to everyone
   - Private chat with specific peer
4. **Send Messages** - Type and tap blue send button
5. **Quick Actions** - Tap + button for photos, location, voice messages
6. **Voice Messages** - Tap mic button, tap again to send

## Architecture

MVVM pattern with SwiftUI and Combine:

- **Models:** `Peer`, `QRMessage`
- **Manager:** `MultipeerManager` (singleton)
- **ViewModel:** `ChatViewModel`
- **Views:** `ChatView`, `AirDropStyleDiscoveryView`, `PeerListView`

## License

MIT License
