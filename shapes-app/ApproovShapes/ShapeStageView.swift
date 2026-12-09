// MIT License
//
// Copyright (c) 2016-present, Approov Ltd.
//
// Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files
// (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge,
// publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so,
// subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
// MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR
// ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH
// THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.


// The large graphic in the middle of the screen: a shape, or a state graphic when there is no shape. It is drawn
// with vector layers on the 160 x 160 grid of the design, filled with the theme colours.

import UIKit

final class ShapeStageView: UIView {
    private(set) var graphic: StageGraphic = .idle

    private let outlineLayer = CAShapeLayer()   // dashed outline
    private let fillLayer = CAShapeLayer()      // the shape
    private let ringLayer = CAShapeLayer()      // circle around the hello tick
    private let markLayer = CAShapeLayer()      // tick, cross or "!" stroke
    private let dotLayer = CAShapeLayer()       // dot of the "!"

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUp()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }

    private func setUp() {
        backgroundColor = .clear
        for layer in [outlineLayer, fillLayer, ringLayer, markLayer, dotLayer] {
            layer.fillColor = nil
            layer.lineCap = .round
            layer.lineJoin = .round
            self.layer.addSublayer(layer)
        }
        isAccessibilityElement = true
        accessibilityTraits = .image
        accessibilityLabel = graphic.accessibilityLabel
    }

    // Shows a graphic. A new shape scales and fades in unless reduce motion is on.
    func show(_ graphic: StageGraphic) {
        let changed = graphic != self.graphic
        self.graphic = graphic
        accessibilityLabel = graphic.accessibilityLabel
        setNeedsLayout()
        layoutIfNeeded()
        guard changed, case .shape = graphic else { return }
        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 0
        fade.toValue = 1
        var animations: [CAAnimation] = [fade]
        if !Theme.reduceMotion {
            let scale = CABasicAnimation(keyPath: "transform.scale")
            scale.fromValue = 0.92
            scale.toValue = 1
            animations.append(scale)
        }
        let group = CAAnimationGroup()
        group.animations = animations
        group.duration = 0.18
        group.timingFunction = CAMediaTimingFunction(name: .easeOut)
        layer.add(group, forKey: "enter")
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let side = min(bounds.width, bounds.height)
        let scale = side / 160
        var transform = CGAffineTransform(translationX: (bounds.width - side) / 2, y: (bounds.height - side) / 2)
            .scaledBy(x: scale, y: scale)
        func path(_ build: (UIBezierPath) -> Void) -> CGPath {
            let bezier = UIBezierPath()
            build(bezier)
            return bezier.cgPath.copy(using: &transform) ?? bezier.cgPath
        }
        func cg(_ color: UIColor) -> CGColor {
            return color.resolvedColor(with: traitCollection).cgColor
        }

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for layer in [outlineLayer, fillLayer, ringLayer, markLayer, dotLayer] {
            layer.frame = bounds
            layer.path = nil
            layer.fillColor = nil
            layer.strokeColor = nil
        }
        let outline = path { $0.append(UIBezierPath(roundedRect: CGRect(x: 12, y: 12, width: 136, height: 136), cornerRadius: 24)) }

        switch graphic {
        case .idle, .unknownShape, .rejected, .noResponse:
            outlineLayer.path = outline
            outlineLayer.strokeColor = cg(Theme.stageOutline)
            outlineLayer.lineWidth = 4 * scale
            outlineLayer.lineDashPattern = [NSNumber(value: Double(12 * scale)), NSNumber(value: Double(10 * scale))]
            if graphic == .rejected {
                markLayer.path = path {
                    $0.move(to: CGPoint(x: 58, y: 58)); $0.addLine(to: CGPoint(x: 102, y: 102))
                    $0.move(to: CGPoint(x: 102, y: 58)); $0.addLine(to: CGPoint(x: 58, y: 102))
                }
                markLayer.strokeColor = cg(Theme.markError)
                markLayer.lineWidth = 10 * scale
            } else if graphic == .noResponse {
                markLayer.path = path { $0.move(to: CGPoint(x: 80, y: 50)); $0.addLine(to: CGPoint(x: 80, y: 92)) }
                markLayer.strokeColor = cg(Theme.markNetwork)
                markLayer.lineWidth = 10 * scale
                dotLayer.path = path { $0.append(UIBezierPath(ovalIn: CGRect(x: 74, y: 106, width: 12, height: 12))) }
                dotLayer.fillColor = cg(Theme.markNetwork)
            }
        case .hello:
            ringLayer.path = path { $0.append(UIBezierPath(ovalIn: CGRect(x: 14, y: 14, width: 132, height: 132))) }
            ringLayer.strokeColor = cg(Theme.markOK)
            ringLayer.lineWidth = 8 * scale
            markLayer.path = path {
                $0.move(to: CGPoint(x: 52, y: 82)); $0.addLine(to: CGPoint(x: 72, y: 102)); $0.addLine(to: CGPoint(x: 110, y: 62))
            }
            markLayer.strokeColor = cg(Theme.markOK)
            markLayer.lineWidth = 10 * scale
        case .shape(let kind):
            let color = cg(Theme.shape(kind))
            fillLayer.fillColor = color
            switch kind {
            case .circle:
                fillLayer.path = path { $0.append(UIBezierPath(ovalIn: CGRect(x: 8, y: 8, width: 144, height: 144))) }
            case .square:
                fillLayer.path = path { $0.append(UIBezierPath(roundedRect: CGRect(x: 12, y: 12, width: 136, height: 136), cornerRadius: 24)) }
            case .rectangle:
                fillLayer.path = path { $0.append(UIBezierPath(roundedRect: CGRect(x: 4, y: 38, width: 152, height: 84), cornerRadius: 18)) }
            case .triangle:
                fillLayer.path = path {
                    $0.move(to: CGPoint(x: 80, y: 18)); $0.addLine(to: CGPoint(x: 148, y: 136))
                    $0.addLine(to: CGPoint(x: 12, y: 136)); $0.close()
                }
                // a wide stroke in the same colour rounds the corners, as in the design
                fillLayer.strokeColor = color
                fillLayer.lineWidth = 16 * scale
            }
        }
        CATransaction.commit()
    }
}
