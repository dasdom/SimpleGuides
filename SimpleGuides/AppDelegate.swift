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
      let window = NSWindow(contentRect: frame.insetBy(dx: 100, dy: 100), styleMask: [.titled, .closable], backing: .buffered, defer: false)
      window.backgroundColor = .orange
      let overlayWindowController = OverlayWindowController(window: window)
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

