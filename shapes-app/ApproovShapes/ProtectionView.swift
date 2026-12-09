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


// The protection meter: which checks the request faces or passed (API key, Approov, Signature), read from the path
// of the shapes URL. Changing the URL in the tutorial updates the meter with no extra code.

import UIKit

// The level the meter shows
struct ProtectionLevel: Equatable {
    let path: String
    let filled: Int?        // segments filled, or nil for a path that is not a Shapes endpoint
    let sentence: String?

    static let segments = ["API key", "Approov", "Signature"]

    // installSignature is message_signature.install from the last shape response, if any
    init(path rawPath: String, installSignature: String?) {
        var path = rawPath
        while path.count > 1 && path.hasSuffix("/") {
            path.removeLast()
        }
        self.path = path
        switch path {
        case "/v1/shapes":
            filled = 1
            sentence = "API key only. Anyone who copies the key can call the API."
        case "/v3/shapes":
            filled = 2
            sentence = "Only the genuine app on a safe device gets a shape."
        case "/v5/shapes" where installSignature == "valid":
            filled = 3
            sentence = "Each request is also signed by this app install."
        case "/v5/shapes" where installSignature == "not_required":
            filled = 2
            sentence = "Message signing is off for this app, so its requests are not signed."
        case "/v5/shapes":
            filled = 2
            sentence = "The API also checks request signatures when message signing is on."
        default:
            filled = nil
            sentence = nil
        }
    }

    var accessibilityLabel: String {
        guard let filled = filled else { return "Protection: GET \(path)" }
        let states = ProtectionLevel.segments.enumerated().map { "\($0.element) \($0.offset < filled ? "on" : "off")" }
        return "Protection: " + states.joined(separator: ", ")
    }
}

final class ProtectionView: UIView {
    private let pathLabel = Theme.label(Theme.path, Theme.inkFaint, lines: 1)
    private let noteLabel = Theme.label(Theme.caption, Theme.inkMuted)
    private let track = UIStackView()
    private let segmentViews = (0..<3).map { SegmentView(position: $0) }

    override init(frame: CGRect) {
        super.init(frame: frame)
        translatesAutoresizingMaskIntoConstraints = false
        let titleLabel = Theme.label(Theme.captionStrong, Theme.ink, lines: 1)
        titleLabel.text = "Protection"
        pathLabel.textAlignment = .right
        pathLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let top = UIStackView(arrangedSubviews: [titleLabel, pathLabel])
        top.axis = .horizontal
        top.alignment = .firstBaseline
        top.spacing = Theme.space2

        track.axis = .horizontal
        track.distribution = .fillEqually
        track.spacing = 4
        segmentViews.forEach { track.addArrangedSubview($0) }
        track.heightAnchor.constraint(greaterThanOrEqualToConstant: 32).isActive = true

        let stack = UIStackView(arrangedSubviews: [top, track, noteLabel])
        stack.axis = .vertical
        stack.spacing = Theme.space2
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
        // one element for screen readers
        isAccessibilityElement = true
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    func show(_ level: ProtectionLevel) {
        pathLabel.text = "GET \(level.path)"
        track.isHidden = level.filled == nil
        noteLabel.isHidden = level.sentence == nil
        noteLabel.text = level.sentence
        for (index, segment) in segmentViews.enumerated() {
            segment.configure(title: ProtectionLevel.segments[index], on: index < (level.filled ?? 0))
        }
        accessibilityLabel = level.accessibilityLabel
    }
}

// One segment of the meter. The outer ends are fully rounded and the inner corners 4pt, so the row reads as one.
private final class SegmentView: UIView {
    private let position: Int
    private let shapeLayer = CAShapeLayer()
    private let tick = UIImageView()
    private let label = Theme.label(Theme.caption, Theme.inkMuted, lines: 1)
    private var on = false

    init(position: Int) {
        self.position = position
        super.init(frame: .zero)
        layer.addSublayer(shapeLayer)
        tick.image = UIImage(systemName: "checkmark",
                             withConfiguration: UIImage.SymbolConfiguration(pointSize: 10, weight: .bold))
        tick.contentMode = .center
        tick.setContentHuggingPriority(.required, for: .horizontal)
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        let content = UIStackView(arrangedSubviews: [tick, label])
        content.axis = .horizontal
        content.spacing = 5
        content.alignment = .center
        content.translatesAutoresizingMaskIntoConstraints = false
        addSubview(content)
        NSLayoutConstraint.activate([
            content.centerXAnchor.constraint(equalTo: centerXAnchor),
            content.centerYAnchor.constraint(equalTo: centerYAnchor),
            content.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 6),
            content.topAnchor.constraint(greaterThanOrEqualTo: topAnchor, constant: 4),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    func configure(title: String, on: Bool) {
        self.on = on
        label.text = title
        label.font = on ? Theme.captionStrong : Theme.caption
        label.textColor = on ? Theme.onActionPrimary : Theme.inkMuted
        tick.tintColor = Theme.onActionPrimary
        tick.isHidden = !on
        setNeedsLayout()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let full = bounds.height / 2
        let inner: CGFloat = 4
        let left = position == 0 ? full : inner
        let right = position == 2 ? full : inner
        let rect = on ? bounds : bounds.insetBy(dx: 0.5, dy: 0.5)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        shapeLayer.frame = bounds
        shapeLayer.path = ProtectionView.roundedPath(rect, left: left, right: right).cgPath
        let traits = traitCollection
        shapeLayer.fillColor = (on ? Theme.actionPrimary : Theme.surfaceSunken).resolvedColor(with: traits).cgColor
        shapeLayer.strokeColor = on ? nil : Theme.line.resolvedColor(with: traits).cgColor
        shapeLayer.lineWidth = 1
        CATransaction.commit()
    }
}

extension ProtectionView {
    // A rectangle with one corner radius on the left side and another on the right
    static func roundedPath(_ r: CGRect, left: CGFloat, right: CGFloat) -> UIBezierPath {
        let left = min(left, r.height / 2), right = min(right, r.height / 2)
        let path = UIBezierPath()
        path.move(to: CGPoint(x: r.minX + left, y: r.minY))
        path.addLine(to: CGPoint(x: r.maxX - right, y: r.minY))
        path.addArc(withCenter: CGPoint(x: r.maxX - right, y: r.minY + right), radius: right,
                    startAngle: -.pi / 2, endAngle: 0, clockwise: true)
        path.addLine(to: CGPoint(x: r.maxX, y: r.maxY - right))
        path.addArc(withCenter: CGPoint(x: r.maxX - right, y: r.maxY - right), radius: right,
                    startAngle: 0, endAngle: .pi / 2, clockwise: true)
        path.addLine(to: CGPoint(x: r.minX + left, y: r.maxY))
        path.addArc(withCenter: CGPoint(x: r.minX + left, y: r.maxY - left), radius: left,
                    startAngle: .pi / 2, endAngle: .pi, clockwise: true)
        path.addLine(to: CGPoint(x: r.minX, y: r.minY + left))
        path.addArc(withCenter: CGPoint(x: r.minX + left, y: r.minY + left), radius: left,
                    startAngle: .pi, endAngle: 3 * .pi / 2, clockwise: true)
        path.close()
        return path
    }
}
