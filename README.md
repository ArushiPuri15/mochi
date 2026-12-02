# Mochi — macOS Desktop Companion

Mochi is a tiny cartoon robot with an ivory-and-mint look that wanders along the bottom of your Mac's screen. Mochi idles, randomly naps/thinks/dances, and opens a little greeting bubble when clicked. This first build is fully local and does not capture your screen or send data anywhere.

## Requirements
- macOS 14 or newer
- Xcode Command Line Tools (`xcode-select --install`)

## Run from Terminal
```bash
cd Mochi
swift run
```

Leave that Terminal window open while Mochi is running. Press Control-C in Terminal to stop Mochi, or right-click the character and choose **Quit Mochi**.

## Build a standalone app bundle
```bash
cd Mochi
swift build -c release
mkdir -p Mochi.app/Contents/MacOS Mochi.app/Contents/Resources
cp .build/release/Mochi Mochi.app/Contents/MacOS/
cp -R .build/release/Mochi_Mochi.resources Mochi.app/Contents/Resources/ 2>/dev/null || true
cat > Mochi.app/Contents/Info.plist <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Mochi</string>
<key>CFBundleIdentifier</key><string>com.arushi.mochi</string>
<key>CFBundleName</key><string>Mochi</string>
<key>CFBundleDisplayName</key><string>Mochi</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
```

## Privacy
This starter has no network code, analytics, screen recording, OCR, microphone access, or file access. Mochi's animation runs locally. Screen understanding and ChatGPT integration are deliberately not included yet; we'll add them only behind an explicit capture-and-review action.

## Current MVP notes
- Movement is a simple horizontal patrol near the bottom of the main display.
- Mochi uses a character illustration with native SwiftUI transforms for mood changes. Dedicated frame-by-frame walk/sleep/dance artwork can replace this in a later polish pass.
- The panel is an always-on-top, borderless macOS panel. macOS may place it above the Dock depending on display and Dock configuration.
