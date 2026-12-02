//  Created by Dominik Hauser on 01.12.26.
//
//


import Cocoa

class OverlayWindowController: NSWindowController {

  var horizontalViews: [HorizontalLineHostView] = []
  var distanceTextFields: [NSTextField] = []
  var viewToMove: NSView?

  func addOverlays() {

    let windowFrame = window?.frame ?? .init(x: 0, y: 0, width: 400, height: 400)
    var viewFrame = CGRect(x: 0, y: 40, width: windowFrame.width, height: 21)
    let lineView1 = HorizontalLineHostView(frame: viewFrame)
    horizontalViews.append(lineView1)

    viewFrame.origin.y = 150
    let lineView2 = HorizontalLineHostView(frame: viewFrame)
    horizontalViews.append(lineView2)

    let textField = NSTextField(labelWithString: "")
    distanceTextFields.append(textField)

    let button = NSButton(title: "Foo", target: self, action: #selector(click))
    button.frame = CGRect(x: 100, y: 100, width: 50, height: 50)
    window?.contentView?.addSubview(button)

    let redView = NSView(frame: NSRect(x: 200, y: 200, width: 100, height: 100))
    redView.wantsLayer = true
    redView.layer?.backgroundColor = NSColor.red.cgColor
    window?.contentView?.addSubview(redView)

    window?.contentView?.addSubview(lineView1)
    window?.contentView?.addSubview(lineView2)
    window?.contentView?.addSubview(textField)

    let panGestureRecognizer = NSPanGestureRecognizer(target: self, action: #selector(pan))
    window?.contentView?.addGestureRecognizer(panGestureRecognizer)
  }

  @objc func pan(_ sender: NSPanGestureRecognizer) {
    guard let contentView = window?.contentView else {
      return
    }

    let location = sender.location(in: contentView)
    print("location: \(location)")

    switch sender.state {
      case .began:
        viewToMove = horizontalViews.first(where: { view in
          let converted = contentView.convert(location, to: view)
          return view.hitTest(converted) != nil
        })
      case .changed:
        if let viewToMove {
          var viewFrame = viewToMove.frame
          viewFrame.origin.y = location.y
          viewToMove.frame = viewFrame
        }

        let sorted = horizontalViews.sorted(by: { $0.frame.midY > $1.frame.midY })
        let firstView = sorted[0]
        let secondView = sorted[1]
        let textField = distanceTextFields[0]
        let distance = Int(firstView.frame.midY - secondView.frame.midY)
        textField.stringValue = "\(distance)"
        textField.frame = CGRect(x: 0, y: (firstView.frame.midY + secondView.frame.midY) / 2 - 10, width: 50, height: 20)
      default:
        viewToMove = nil
    }
  }

  @objc func click(_ sender: NSButton) {
    print("click")
  }
}
