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

  var overlayWindowController: OverlayWindowController?

  func applicationDidFinishLaunching(_ aNotification: Notification) {
    if let frame = NSScreen.main?.frame {
      let panel = NSPanel(contentRect: frame, styleMask: [.nonactivatingPanel], backing: .buffered, defer: false)
      panel.backgroundColor = .clear
      panel.isFloatingPanel = true
      panel.level = .screenSaver
      panel.hidesOnDeactivate = false
      let overlayWindowController = OverlayWindowController(window: panel)
      overlayWindowController.showWindow(nil)

      overlayWindowController.addOverlays()

      self.overlayWindowController = overlayWindowController
    }
  }

  func applicationWillTerminate(_ aNotification: Notification) {
    // Insert code here to tear down your application
  }

  func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }


}

