import Foundation
import AppKit

_ = NSApplication.shared

// Use Spotlight to find Chrome regardless of install location
let findTask = Process()
findTask.executableURL = URL(fileURLWithPath: "/usr/bin/mdfind")
findTask.arguments = ["kMDItemCFBundleIdentifier == 'com.google.Chrome'"]
let pipe = Pipe()
findTask.standardOutput = pipe
findTask.standardError = Pipe()

do {
    try findTask.run()
    findTask.waitUntilExit()
} catch {
    showError("Spotlight search failed", detail: error.localizedDescription)
    exit(1)
}

let data = pipe.fileHandleForReading.readDataToEndOfFile()
let output = String(data: data, encoding: .utf8) ?? ""
let chromePaths = output.components(separatedBy: "\n")
    .map { $0.trimmingCharacters(in: .whitespaces) }
    .filter { $0.hasSuffix(".app") && !$0.isEmpty }

guard let chromeBundlePath = chromePaths.first else {
    showError(
        "Google Chrome not found",
        detail: "Install Google Chrome from google.com/chrome, then try again."
    )
    exit(1)
}

let chromeExecutable = "\(chromeBundlePath)/Contents/MacOS/Google Chrome"
guard FileManager.default.isExecutableFile(atPath: chromeExecutable) else {
    showError(
        "Chrome executable missing",
        detail: "Found bundle at \(chromeBundlePath) but executable is not accessible."
    )
    exit(1)
}

let launchTask = Process()
launchTask.executableURL = URL(fileURLWithPath: chromeExecutable)
// =complete forces ui::kAXModeComplete, the full accessibility mode bundle that
// INCLUDES kHTML (exposes HTML tag names + DOM id/class attributes via the AX API).
// Plain --force-renderer-accessibility uses a screen-reader bundle that omits kHTML.
// kHTML still activates lazily: it serves data once an AX client reads the tree, so
// chrome://accessibility/ may show "HTML" off while idle and on once a client connects.
launchTask.arguments = ["--force-renderer-accessibility=complete"]

do {
    try launchTask.run()
} catch {
    showError("Could not launch Chrome", detail: error.localizedDescription)
    exit(1)
}

exit(0)

func showError(_ title: String, detail: String) {
    let alert = NSAlert()
    alert.messageText = title
    alert.informativeText = detail
    alert.alertStyle = .critical
    alert.addButton(withTitle: "OK")
    alert.runModal()
}
