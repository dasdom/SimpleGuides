//  Created by Dominik Hauser on 01.12.26.
//
//


import Cocoa

enum Orientation {
  case horizontal
  case vertical
}

class LineHostView: NSView {
  let id: UUID
  static let handleSize: CGFloat = 21
  let interactionView: NSView
  let lineView: NSView
  let orientation: Orientation

  init(offset: CGFloat, screenSize: NSSize, orientation: Orientation) {
    id = UUID()
    self.orientation = orientation
    
    interactionView = NSView()
    interactionView.wantsLayer = true
    interactionView.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor

    lineView = NSView()
    lineView.wantsLayer = true
    lineView.layer?.backgroundColor = NSColor.labelColor.withAlphaComponent(0.7).cgColor

    let systemSymbolName: String
    let viewFrame: NSRect
    switch orientation {
      case .horizontal:
        systemSymbolName = "arrow.up.and.line.horizontal.and.arrow.down"
        interactionView.frame = CGRect(x: 10, y: 0, width: Self.handleSize, height: Self.handleSize)
        lineView.frame = CGRect(x: 0, y: Self.handleSize/2, width: screenSize.width, height: 1)
        viewFrame = NSRect(x: 0, y: offset, width: screenSize.width, height: Self.handleSize)
      case .vertical:
        systemSymbolName = "arrow.left.and.line.vertical.and.arrow.right"
        interactionView.frame = CGRect(x: 0, y: screenSize.height - Self.handleSize - 10 - 30, width: Self.handleSize, height: Self.handleSize)
        lineView.frame = CGRect(x: Self.handleSize/2, y: 0, width: 1, height: screenSize.height)
        viewFrame = NSRect(x: offset, y: 0, width: Self.handleSize, height: screenSize.height)
    }

    let imageView = NSImageView(image: NSImage(systemSymbolName: systemSymbolName, accessibilityDescription: nil) ?? NSImage())
    imageView.translatesAutoresizingMaskIntoConstraints = false
    interactionView.addSubview(imageView)

    NSLayoutConstraint.activate([
      imageView.topAnchor.constraint(equalTo: interactionView.topAnchor),
      imageView.leadingAnchor.constraint(equalTo: interactionView.leadingAnchor),
      imageView.bottomAnchor.constraint(equalTo: interactionView.bottomAnchor),
      imageView.trailingAnchor.constraint(equalTo: interactionView.trailingAnchor),
    ])

    super.init(frame: viewFrame)

    wantsLayer = true
//    layer?.backgroundColor = NSColor.yellow.cgColor

    addSubview(lineView)
    addSubview(interactionView)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func updateLayer() {
    super.updateLayer()

    lineView.layer?.backgroundColor = NSColor.labelColor.withAlphaComponent(0.7).cgColor
    interactionView.layer?.backgroundColor = NSColor.controlBackgroundColor.cgColor
  }

  override func hitTest(_ point: NSPoint) -> NSView? {
    interactionView.frame.contains(point) ? self : nil
  }
}
