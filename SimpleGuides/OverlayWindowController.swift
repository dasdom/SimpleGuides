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
    var lineView = LineHostView(offset: 40, screenSize: windowFrame.size, orientation: .horizontal)
    horizontalViews.append(lineView)

    lineView = LineHostView(offset: 150, screenSize: windowFrame.size, orientation: .horizontal)
    horizontalViews.append(lineView)

    var textField = NSTextField(labelWithString: "")
    horizontalDistanceTextFields.append(textField)

    lineView = LineHostView(offset: 50, screenSize: windowFrame.size, orientation: .vertical)
    verticalViews.append(lineView)

    lineView = LineHostView(offset: 150, screenSize: windowFrame.size, orientation: .vertical)
    verticalViews.append(lineView)

    textField = NSTextField(labelWithString: "")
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
        var distance = Int(previousView.frame.midY - viewToMove.frame.midY)
        let textField = horizontalDistanceTextFields[previousIndex]
        textField.stringValue = "\(distance)"
        textField.frame = CGRect(x: 10, y: (previousView.frame.midY + viewToMove.frame.midY) / 2 - LineHostView.handleSize/2, width: 50, height: 20)
      }
      if index < horizontalViews.count - 1 {
        let nextIndex = index + 1
        let nextView = horizontalViews[nextIndex]
        var distance = Int(nextView.frame.midY - viewToMove.frame.midY)
        let textField = horizontalDistanceTextFields[nextIndex]
        textField.stringValue = "\(distance)"
        textField.frame = CGRect(x: 10, y: (nextView.frame.midY + viewToMove.frame.midY) / 2 - LineHostView.handleSize/2, width: 50, height: 20)
      }
    }


    var sorted = horizontalViews.sorted(by: { $0.frame.midY > $1.frame.midY })
    var firstView = sorted[0]
    var secondView = sorted[1]
    var textField = horizontalDistanceTextFields[0]
    var distance = Int(firstView.frame.midY - secondView.frame.midY)
    textField.stringValue = "\(distance)"
    textField.frame = CGRect(x: 10, y: (firstView.frame.midY + secondView.frame.midY) / 2 - LineHostView.handleSize/2, width: 50, height: 20)

    sorted = verticalViews.sorted(by: { $0.frame.midY > $1.frame.midY })
    firstView = sorted[0]
    secondView = sorted[1]
    textField = verticalDistanceTextFields[0]
    distance = Int(firstView.frame.midX + secondView.frame.midX)
    textField.stringValue = "\(distance)"
    textField.frame = CGRect(x: (firstView.frame.midX + secondView.frame.midX) / 2 - LineHostView.handleSize/2, y: 10, width: 50, height: 20)
  }
}
