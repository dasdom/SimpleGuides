//  Created by Dominik Hauser on 01.12.26.
//  
//


import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {

  // Attack plan
  // [x] Window with moveable line
  // [x] Full screen window
  // [x] Invisible full screen window
  // [x] Invisible full screen window with moveable lines
  // [x] Menubar app
  // [x] Show and hide lines
  // [x] Add and remove lines
  // [x] React to appearance changes
  // [x] Make line color adjustable
  // [ ] Add loupe around a line while moving the line
  // [ ] Move line with keyboard

  var overlayWindowController: OverlayWindowController?
  var statusBar: NSStatusBar?
  var statusBarItem: NSStatusItem?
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

    let addHorizontalLineMenuItem = NSMenuItem(title: "Add Horizontal Guide", action: #selector(addHorizontal), keyEquivalent: "")
    menu.addItem(addHorizontalLineMenuItem)

    let addVerticalLineMenuItem = NSMenuItem(title: "Add Vertical Guide", action: #selector(addVertical), keyEquivalent: "")
    menu.addItem(addVerticalLineMenuItem)

    menu.addItem(NSMenuItem.separator())

    let randomLineColorMenuItem = NSMenuItem(title: "Random Line Color", action: #selector(randomLineColor), keyEquivalent: "")
    menu.addItem(randomLineColorMenuItem)

    let resetLineColorMenuItem = NSMenuItem(title: "Reset Line Color", action: #selector(resetLineColor), keyEquivalent: "")
    menu.addItem(resetLineColorMenuItem)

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
      sender.title = "Show"
    } else {
      mainWindow?.contentView?.isHidden = false
      sender.title = "Hide"
    }
  }

  @objc func addHorizontal(_ sender: NSMenuItem) {
    overlayWindowController?.addLine(orientation: .horizontal)
  }

  @objc func addVertical(_ sender: NSMenuItem) {
    overlayWindowController?.addLine(orientation: .vertical)
  }

  @objc func randomLineColor(_ sender: NSMenuItem) {
    overlayWindowController?.randomLineColor()
  }

  @objc func resetLineColor(_ sender: NSMenuItem) {
    overlayWindowController?.resetLineColor()
  }
}
