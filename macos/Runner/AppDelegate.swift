import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  var aboutWindow: NSWindow?

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  @IBAction func showAboutWindow(_ sender: Any?) {
    if let existing = aboutWindow {
      existing.makeKeyAndOrderFront(nil)
      NSApp.activate(ignoringOtherApps: true)
      return
    }

    let image = NSImage(named: "AppIcon") ?? NSApp.applicationIconImage
    let icon = NSImageView(image: image!)
    icon.frame = NSRect(x: 0, y: 0, width: 128, height: 128)
    icon.imageScaling = .scaleProportionallyUpOrDown

    let appName = "SpagettiCollector"
    let version = "Version 1.0.0"
    let copyright = "© 2025 NandrIllusions. All rights reserved."
    let github = "https://github.com/Nevrik-core"

    let text = NSTextView(frame: NSRect(x: 0, y: 0, width: 300, height: 100))
    text.isEditable = false
    text.drawsBackground = false
    text.alignment = .center
    text.textContainerInset = NSSize(width: 0, height: 4)

    let attrString = NSMutableAttributedString()
    attrString.append(NSAttributedString(string: "\(appName)\n", attributes: [
      .font: NSFont.boldSystemFont(ofSize: 16)
    ]))
    attrString.append(NSAttributedString(string: "\(version)\n", attributes: [
      .font: NSFont.systemFont(ofSize: 13)
    ]))
    attrString.append(NSAttributedString(string: "\(copyright)\n", attributes: [
      .font: NSFont.systemFont(ofSize: 12)
    ]))
    attrString.append(NSAttributedString(string: "\n"))
    attrString.append(NSAttributedString(string: github, attributes: [
      .link: URL(string: github)!,
      .foregroundColor: NSColor.systemBlue,
      .underlineStyle: NSUnderlineStyle.single.rawValue
    ]))

    text.textStorage?.setAttributedString(attrString)

    let stack = NSStackView(views: [icon, text])
    stack.orientation = .vertical
    stack.spacing = 10
    stack.edgeInsets = NSEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)

    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 360, height: 260),
      styleMask: [.titled, .closable],
      backing: .buffered,
      defer: false
    )
    window.center()
    window.title = "About SpagettiCollector"
    window.contentView = stack
    window.isReleasedWhenClosed = false
    window.makeKeyAndOrderFront(nil)


    window.delegate = self

    self.aboutWindow = window
    NSApp.activate(ignoringOtherApps: true)
  }
}



extension AppDelegate: NSWindowDelegate {
  func windowWillClose(_ notification: Notification) {
    if let closing = notification.object as? NSWindow, closing == aboutWindow {
      aboutWindow = nil
    }
  }
}

