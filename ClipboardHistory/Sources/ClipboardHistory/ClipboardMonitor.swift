import AppKit
import Foundation

final class ClipboardMonitor: ObservableObject {
    static let shared = ClipboardMonitor()

    private let pasteboard = NSPasteboard.general
    private var lastChangeCount: Int = 0
    private var lastTextContent: String?
    private var lastImageData: Data?
    private var timer: Timer?
    var skipNextChange = false

    private init() {
        lastChangeCount = pasteboard.changeCount
        startPolling()
    }

    func startPolling() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkPasteboard()
        }
    }

    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }

    private func checkPasteboard() {
        let currentChangeCount = pasteboard.changeCount
        guard currentChangeCount != lastChangeCount else { return }
        lastChangeCount = currentChangeCount

        if skipNextChange {
            skipNextChange = false
            return
        }

        // Check for text
        if let text = pasteboard.string(forType: .string), !text.isEmpty {
            if text != lastTextContent {
                lastTextContent = text
                lastImageData = nil
                DataStore.shared.addItem(type: .text, content: text)
            }
            return
        }

        // Check for image
        if let image = pasteboard.readObjects(forClasses: [NSImage.self], options: nil)?.first as? NSImage {
            if let tiffData = image.tiffRepresentation {
                if tiffData != lastImageData {
                    lastImageData = tiffData
                    lastTextContent = nil
                    let filename = ImageStore.shared.save(image)
                    DataStore.shared.addItem(type: .image, imagePath: filename)
                }
            }
        }
    }
}
