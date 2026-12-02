//  Created by Dominik Hauser on 01.12.26.
//
//


import Cocoa

class HorizontalLineHostView: NSView {

  let interactionView: NSView
  let lineView: NSView

  override init(frame frameRect: NSRect) {
    interactionView = NSView()
    interactionView.wantsLayer = true
    interactionView.layer?.backgroundColor = NSColor.yellow.cgColor
    interactionView.frame = CGRect(x: 10, y: 0, width: 20, height: frameRect.height)

    lineView = NSView()
    lineView.wantsLayer = true
    lineView.layer?.backgroundColor = NSColor.black.cgColor
    lineView.frame = CGRect(x: 0, y: frameRect.height/2, width: frameRect.width, height: 1)

    super.init(frame: frameRect)

//    wantsLayer = true

//    layer?.backgroundColor = NSColor.brown.cgColor

    addSubview(lineView)
    addSubview(interactionView)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

//  override func draw(_ dirtyRect: NSRect) {
//    super.draw(dirtyRect)
//
//
//
//  }
//
  override func hitTest(_ point: NSPoint) -> NSView? {
    interactionView.frame.contains(point) ? self : nil
  }
}
