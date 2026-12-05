//  Created by Dominik Hauser on 01.12.26.
//  
//


import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {

  // Attack plan
  // 1. Window with moveable line
  // 2. Full screen window
  // 3. Invisible full screen window
  // 4. Invisible full screen window with moveable lines
  // 5. Menubar app
  // 6. Show and hide lines
  // 7. Add and remove lines
  // 8. React to appearance changes
  // 9. Make line color adjustable

  var overlayWindowController: OverlayWindowController?
  var statusBar: NSStatusBar?
  var statusBarItem: NSStatusItem?
  var toggleMenuItem: NSMenuItem?
  var app: NSApplication {
    NSApplication.shared
  }
  var mainWindow: NSWindow? {
    overlayWindowController?.window
  }
  var shown: Bool {
    false == mainWindow?.contentView?.isHidden
  }

  func applicationDidFinishLaunching(_ aNotification: Notification) {
    if let frame = NSScreen.main?.frame {
      let overlayWindowController = OverlayWindowController(window: panel(frame))
      overlayWindowController.showWindow(nil)

      overlayWindowController.addOverlays()

      self.overlayWindowController = overlayWindowController
    }

    statusBar = NSStatusBar.system
    statusBarItem = statusBar?.statusItem(withLength: NSStatusItem.variableLength)
    statusBarItem?.button?.image = NSImage(systemSymbolName: "line.3.crossed.swirl.circle.fill",
                                           accessibilityDescription: nil)

    let menu = NSMenu(title: "Hello")

    let toggleMenuItem = NSMenuItem(title: "Hide", action: #selector(toggleLines), keyEquivalent: "")
    menu.addItem(toggleMenuItem)
    self.toggleMenuItem = toggleMenuItem

    menu.addItem(NSMenuItem.separator())

    let quitMenuItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")
    menu.addItem(quitMenuItem)

    statusBarItem?.menu = menu

    app.setActivationPolicy(.accessory)
  }

  func applicationWillTerminate(_ aNotification: Notification) {
    // Insert code here to tear down your application
  }

  func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}

extension AppDelegate {
  func panel(_ frame: NSRect) -> NSPanel {
    let panel = NSPanel(contentRect: frame, styleMask: [.nonactivatingPanel], backing: .buffered, defer: false)
    panel.backgroundColor = .clear
    panel.isFloatingPanel = true
    panel.level = .screenSaver
    panel.hidesOnDeactivate = false
    panel.hasShadow = false
    return panel
  }
}

extension AppDelegate {
  @objc func quit(_ sender: NSMenuItem) {
    app.terminate(self)
  }

  @objc func toggleLines(_ sender: NSMenuItem) {
    if shown {
      mainWindow?.contentView?.isHidden = true
      toggleMenuItem?.title = "Show"
    } else {
      mainWindow?.contentView?.isHidden = false
      toggleMenuItem?.title = "Hide"
    }
  }
}
