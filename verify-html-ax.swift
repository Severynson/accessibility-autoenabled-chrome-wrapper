#!/usr/bin/env swift
// Verify Chrome is serving kHTML (DOM id/class) via the macOS Accessibility API.
// Usage: 1) Quit Chrome fully. 2) Launch via the wrapper app. 3) Open any web page.
//        4) Run: swift verify-html-ax.swift   (grant Terminal Accessibility access)
import Foundation
import AppKit
import ApplicationServices

guard AXIsProcessTrusted() else {
    print("❌ This script's host (Terminal) lacks Accessibility permission.")
    print("   System Settings → Privacy & Security → Accessibility → enable your terminal.")
    exit(1)
}
guard let chrome = NSRunningApplication
    .runningApplications(withBundleIdentifier: "com.google.Chrome").first else {
    print("❌ Chrome not running."); exit(1)
}

let axApp = AXUIElementCreateApplication(chrome.processIdentifier)
func attr(_ el: AXUIElement, _ k: String) -> CFTypeRef? {
    var v: CFTypeRef?; AXUIElementCopyAttributeValue(el, k as CFString, &v); return v
}
func children(_ el: AXUIElement) -> [AXUIElement] {
    (attr(el, "AXChildren") as? [AXUIElement]) ?? []
}

chrome.activate(options: [.activateAllWindows])
Thread.sleep(forTimeInterval: 1.0)

var domHits = 0, nodes = 0, inWebArea = false
func walk(_ el: AXUIElement, depth: Int = 0) {
    guard depth < 40 else { return }
    nodes += 1
    let role = attr(el, "AXRole") as? String ?? "?"
    // Once inside an AXWebArea, every id/class is real page HTML (not browser UI)
    let here = inWebArea || role == "AXWebArea"
    let id = attr(el, "AXDOMIdentifier").map { "\($0)" } ?? ""
    let cls = attr(el, "AXDOMClassList").map { "\($0)".replacingOccurrences(of: "\n", with: "") } ?? ""
    if !id.isEmpty || (cls != "" && cls != "(\n)" && cls != "()") {
        domHits += 1
        if here {   // only print page DOM, skip native browser widgets
            print("  [PAGE \(role)] id='\(id)' class=\(cls.prefix(50))")
        }
    }
    let wasInWeb = inWebArea
    inWebArea = here
    for c in children(el) { walk(c, depth: depth + 1) }
    inWebArea = wasInWeb
}

print("Scanning Chrome AX tree...\n")
walk(axApp)
print("\nNodes scanned: \(nodes)   Nodes with DOM id/class: \(domHits)")
if domHits > 0 {
    print("✅ kHTML ACTIVE — Chrome is exposing HTML tag names + DOM attributes.")
} else {
    print("⚠️  No DOM attributes found. Make sure a real web page tab is frontmost,")
    print("   and that Chrome was launched via the wrapper (=complete flag) after a full quit.")
}
