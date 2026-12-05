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
    let windowFrame = window?.frame ?? .init(x: 0, y: 0, width: 400, height: 400)
    addLine(orientation: .horizontal, screenSize: windowFrame.size)
    addLine(orientation: .horizontal, screenSize: windowFrame.size)
    addLine(orientation: .horizontal, screenSize: windowFrame.size)

    var lineView = LineHostView(offset: 50, screenSize: windowFrame.size, orientation: .vertical)
    verticalViews.append(lineView)

    lineView = LineHostView(offset: 150, screenSize: windowFrame.size, orientation: .vertical)
    verticalViews.append(lineView)

    let textField = NSTextField(labelWithString: "")
    verticalDistanceTextFields.append(textField)

    horizontalViews.forEach({
      window?.contentView?.addSubview($0)
    })
    horizontalDistanceTextFields.forEach({
      window?.contentView?.addSubview($0)
    })

    verticalViews.forEach({
      window?.contentView?.addSubview($0)
    })
    verticalDistanceTextFields.forEach({
      window?.contentView?.addSubview($0)
    })

    let panGestureRecognizer = NSPanGestureRecognizer(target: self, action: #selector(pan))
    window?.contentView?.addGestureRecognizer(panGestureRecognizer)

    updateTextFields()
  }

  func addLine(orientation: Orientation, screenSize: NSSize) {
    switch orientation {
      case .horizontal:
        let offset: CGFloat = screenSize.height/2 + 20 * CGFloat(horizontalViews.count)
        let lineView = LineHostView(offset: offset, screenSize: screenSize, orientation: .horizontal)
        horizontalViews.append(lineView)
        if horizontalViews.count > 1 {
          horizontalDistanceTextFields.append(NSTextField(labelWithString: ""))
        }
      case .vertical:
        let offset: CGFloat = screenSize.width/2 + 20 * CGFloat(horizontalViews.count)
        let lineView = LineHostView(offset: offset, screenSize: screenSize, orientation: .vertical)
        verticalViews.append(lineView)
        if verticalViews.count > 1 {
          verticalDistanceTextFields.append(NSTextField(labelWithString: ""))
        }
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
              viewFrame.origin.y = floor(location.y)
            case .vertical:
              viewFrame.origin.x = floor(location.x)
          }
          viewToMove.frame = viewFrame
        }

        updateTextFields()
      default:
        viewToMove = nil
    }
  }

  func updateTextFields() {
    guard let viewToMove else {
      return
    }
    if let index = horizontalViews.firstIndex(of: viewToMove) {
      if index > 0 {
        let previousIndex = index - 1
        let previousView = horizontalViews[previousIndex]
        let distance = Int(viewToMove.frame.midY - previousView.frame.midY)
        if distance < 0 {
          horizontalViews.sort(by: { $0.frame.midY < $1.frame.midY })
          updateTextFields()
          return
        }
        let textField = horizontalDistanceTextFields[previousIndex]
        textField.stringValue = "\(distance)"
        textField.frame = CGRect(x: 10, y: (previousView.frame.midY + viewToMove.frame.midY) / 2 - LineHostView.handleSize/2, width: 50, height: 20)
      }
      if index < horizontalViews.count - 1 {
        let nextIndex = index + 1
        let nextView = horizontalViews[nextIndex]
        let distance = Int(nextView.frame.midY - viewToMove.frame.midY)
        if distance < 0 {
          horizontalViews.sort(by: { $0.frame.midY < $1.frame.midY })
          updateTextFields()
          return
        }
        let textField = horizontalDistanceTextFields[index]
        textField.stringValue = "\(distance)"
        textField.frame = CGRect(x: 10, y: (nextView.frame.midY + viewToMove.frame.midY) / 2 - LineHostView.handleSize/2, width: 50, height: 20)
      }
    }

    let sorted = verticalViews.sorted(by: { $0.frame.midY > $1.frame.midY })
    let firstView = sorted[0]
    let secondView = sorted[1]
    let textField = verticalDistanceTextFields[0]
    let distance = Int(firstView.frame.midX + secondView.frame.midX)
    textField.stringValue = "\(distance)"
    textField.frame = CGRect(x: (firstView.frame.midX + secondView.frame.midX) / 2 - LineHostView.handleSize/2, y: 10, width: 50, height: 20)
  }
}
