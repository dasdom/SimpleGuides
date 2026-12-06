//  Created by Dominik Hauser on 01.12.26.
//
//


import Cocoa

class OverlayWindowController: NSWindowController {

  var horizontalViews: [LineHostView] = []
  var horizontalDistanceTextFields: [NSTextField] = []

  var verticalViews: [LineHostView] = []
  var verticalDistanceTextFields: [NSTextField] = []
  var viewToMove: LineHostView?

  func addOverlays() {
    addLine(orientation: .horizontal)
    addLine(orientation: .horizontal)
    addLine(orientation: .horizontal)

    addLine(orientation: .vertical)
    addLine(orientation: .vertical)
    addLine(orientation: .vertical)

    let panGestureRecognizer = NSPanGestureRecognizer(target: self, action: #selector(pan))
    window?.contentView?.addGestureRecognizer(panGestureRecognizer)
  }

  func addLine(orientation: Orientation) {
    let windowFrame = window?.frame ?? .init(x: 0, y: 0, width: 400, height: 400)
    let screenSize = windowFrame.size
    switch orientation {
      case .horizontal:
        let offset: CGFloat = screenSize.height/2 + 40 * CGFloat(horizontalViews.count)
        let lineView = LineHostView(offset: offset, screenSize: screenSize, orientation: .horizontal)
        horizontalViews.append(lineView)
        window?.contentView?.addSubview(lineView)
        if horizontalViews.count > 1 {
          let textField = NSTextField(labelWithString: "")
          horizontalDistanceTextFields.append(textField)
          window?.contentView?.addSubview(textField)
        }
      case .vertical:
        let offset: CGFloat = screenSize.width/2 + 40 * CGFloat(verticalViews.count)
        let lineView = LineHostView(offset: offset, screenSize: screenSize, orientation: .vertical)
        verticalViews.append(lineView)
        window?.contentView?.addSubview(lineView)
        if verticalViews.count > 1 {
          let textField = NSTextField(labelWithString: "")
          verticalDistanceTextFields.append(textField)
          window?.contentView?.addSubview(textField)
        }
    }
    updateTextFields(screenSize: screenSize)
  }

  func randomLineColor() {
    let color = NSColor(calibratedHue: CGFloat.random(in: 0..<1), saturation: 1, brightness: 0.8, alpha: 0.7)
    for lineView in (horizontalViews + verticalViews) {
      lineView.lineView.layer?.backgroundColor = color.cgColor
    }
  }

  func resetLineColor() {
    for lineView in (horizontalViews + verticalViews) {
      lineView.lineView.layer?.backgroundColor = NSColor.labelColor.withAlphaComponent(0.7).cgColor
    }
  }

  @objc func pan(_ sender: NSPanGestureRecognizer) {
    guard let contentView = window?.contentView else {
      return
    }

    let location = sender.location(in: contentView)
    print("location: \(location)")

    switch sender.state {
      case .began:
        viewToMove = (horizontalViews + verticalViews).first(where: { view in
          let converted = contentView.convert(location, to: view)
          return view.hitTest(converted) != nil
        })
      case .changed:
        if let viewToMove {
          var viewFrame = viewToMove.frame
          switch viewToMove.orientation {
            case .horizontal:
              viewFrame.origin.y = floor(location.y - viewFrame.height/2)
            case .vertical:
              viewFrame.origin.x = floor(location.x - viewFrame.width/2)
          }
          viewToMove.frame = viewFrame
        }

        let windowFrame = window?.frame ?? .init(x: 0, y: 0, width: 400, height: 400)
        updateTextFields(screenSize: windowFrame.size)
      default:
        viewToMove = nil
    }
  }

  func updateTextFields(screenSize: NSSize) {
    let orientation = viewToMove?.orientation

    if (orientation == nil || orientation == .horizontal),
       horizontalViews.count > 1 {
      for index in 1..<horizontalViews.count {
        let previousIndex = index - 1
        let previousView = horizontalViews[previousIndex]
        let thisView = horizontalViews[index]
        let distance = Int(thisView.frame.midY - previousView.frame.midY)
        if distance < 0 {
          horizontalViews.sort(by: { $0.frame.midY < $1.frame.midY })
          updateTextFields(screenSize: screenSize)
          return
        }
        let textField = horizontalDistanceTextFields[previousIndex]
        textField.stringValue = "\(distance)"
        textField.frame = CGRect(x: 10, y: (previousView.frame.midY + thisView.frame.midY) / 2 - LineHostView.handleSize/2, width: 50, height: 20)
      }
    }

    if (orientation == nil || orientation == .vertical),
       verticalViews.count > 1 {
      for index in 1..<verticalViews.count {
        let previousIndex = index - 1
        let previousView = verticalViews[previousIndex]
        let thisView = verticalViews[index]
        let distance = Int(thisView.frame.midX - previousView.frame.midX)
        if distance < 0 {
          verticalViews.sort(by: { $0.frame.midX < $1.frame.midX })
          updateTextFields(screenSize: screenSize)
          return
        }
        let textField = verticalDistanceTextFields[previousIndex]
        textField.stringValue = "\(distance)"
        textField.frame = CGRect(x: (previousView.frame.midX + thisView.frame.midX) / 2 - LineHostView.handleSize/2, y: screenSize.height - 60, width: 50, height: 20)
      }
    }
  }
}
