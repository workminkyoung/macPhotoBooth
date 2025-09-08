# PhotoBoothApp

Minimal macOS SwiftUI project scaffold for a Photo Booth style app.

## Requirements

- macOS 13+
- Xcode 15+
- Homebrew (for XcodeGen)

## Setup

```bash
cd ~/PhotoBoothApp
xcodegen generate
open PhotoBoothApp.xcodeproj
```

Run the `PhotoBoothApp` scheme. The window includes a placeholder preview, capture and save buttons, and fullscreen toggle.

Next steps:

- Integrate `AVCaptureSession` for real camera preview and photo capture
- Add App Sandbox entitlements if targeting Mac App Store
- Add app icon in `Resources/Assets.xcassets`
