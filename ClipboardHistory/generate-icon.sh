#!/bin/bash
set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
ICONSET_DIR="$PROJECT_DIR/Icon.iconset"
ICNS_FILE="$PROJECT_DIR/Icon.icns"

echo "=== 生成 App 图标 ==="

# Remove old
rm -rf "$ICONSET_DIR"
mkdir -p "$ICONSET_DIR"

# Use Swift to render the clipboard SF Symbol with light blue tint
cat > /tmp/gen_icon.swift << 'SWIFT'
import AppKit

let sizes: [(Int, String)] = [
    (16, "icon_16x16.png"),
    (32, "icon_16x16@2x.png"),
    (32, "icon_32x32.png"),
    (64, "icon_32x32@2x.png"),
    (128, "icon_128x128.png"),
    (256, "icon_128x128@2x.png"),
    (256, "icon_256x256.png"),
    (512, "icon_256x256@2x.png"),
    (512, "icon_512x512.png"),
    (1024, "icon_512x512@2x.png"),
]

let iconset = CommandLine.arguments[1]
let tintColor = NSColor(red: 0.29, green: 0.62, blue: 1.0, alpha: 1.0)

for (size, name) in sizes {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()

    // Background rounded rect
    let bgRect = NSRect(x: 0, y: 0, width: size, height: size)
    let bgPath = NSBezierPath(roundedRect: bgRect.insetBy(dx: CGFloat(size) * 0.08, dy: CGFloat(size) * 0.08),
                               xRadius: CGFloat(size) * 0.22,
                               yRadius: CGFloat(size) * 0.22)
    tintColor.setFill()
    bgPath.fill()

    // Clipboard symbol
    if let symbol = NSImage(systemSymbolName: "clipboard", accessibilityDescription: nil) {
        let symbolConfig = NSImage.SymbolConfiguration(pointSize: CGFloat(size) * 0.52, weight: .medium)
        if let configured = symbol.withSymbolConfiguration(symbolConfig) {
            let whiteImage = configured.copy() as! NSImage
            whiteImage.lockFocus()
            NSColor.white.setFill()
            NSRect(origin: .zero, size: whiteImage.size).fill(using: .sourceIn)
            whiteImage.unlockFocus()

            let symbolSize = whiteImage.size
            let symbolOrigin = NSPoint(
                x: (CGFloat(size) - symbolSize.width) / 2,
                y: (CGFloat(size) - symbolSize.height) / 2
            )
            whiteImage.draw(at: symbolOrigin, from: .zero, operation: .sourceOver, fraction: 1.0)
        }
    }

    image.unlockFocus()

    guard let tiff = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff),
          let png = bitmap.representation(using: .png, properties: [:]) else {
        print("Failed to generate \(name)")
        exit(1)
    }

    try! png.write(to: URL(fileURLWithPath: "\(iconset)/\(name)"))
    print("  \(name)")
}

print("Done")
SWIFT

swift /tmp/gen_icon.swift "$ICONSET_DIR"

# Convert iconset to icns
echo ""
echo "Converting to .icns..."
iconutil -c icns "$ICONSET_DIR" -o "$ICNS_FILE"
rm -rf "$ICONSET_DIR"

echo "Done: $ICNS_FILE"
SWIFT
