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


// The Shapes screen: header, protection meter, stage, result card and action bar. Main.storyboard uses it as the
// view of ViewController, which makes the requests and passes each result to show(_:).

import UIKit

final class ShapesView: UIView {
    let helloButton = ShapesView.makeButton(title: "Say hello", primary: false)
    let shapeButton = ShapesView.makeButton(title: "Get shape", primary: true)

    private let titleLabel = Theme.label(Theme.title, Theme.ink)
    private let subtitleLabel = Theme.label(Theme.subtitle, Theme.inkMuted)
    private let protectionView = ProtectionView()
    private let stageArea = UIView()
    private let stageView = ShapeStageView()
    private let stageCaption = Theme.label(Theme.caption, Theme.inkMuted)
    private let cardScroll = UIScrollView()
    private let cardView = ResultCardView()
    private let toast = Theme.label(Theme.caption, Theme.onActionPrimary, lines: 1)
    private var cardHidden: NSLayoutConstraint!
    private var stageAreaMinimum: NSLayoutConstraint!

    private var shapesPath = ""
    private var installSignature: String?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUp()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }

    // MARK: - State

    // Sets the subtitle and the shapes path that the protection meter reads
    func configure(subtitle: String, shapesPath: String) {
        subtitleLabel.text = subtitle
        self.shapesPath = shapesPath
        protectionView.show(ProtectionLevel(path: shapesPath, installSignature: installSignature))
        showIdle()
    }

    // Before the first request
    func showIdle() {
        stageView.show(.idle)
        setCaption("Tap Get shape to call the API")
    }

    // While a request is in flight: the previous card stays
    func showLoading(path: String, from button: UIButton) {
        stageView.show(.idle)
        setCaption("Calling \(path)…")
        // with reduce motion on, a still ring takes the place of the spinning indicator
        if Theme.reduceMotion {
            button.configuration?.image = Self.stillSpinner
        } else {
            button.configuration?.showsActivityIndicator = true
        }
    }

    // The result of a request
    func show(_ result: ShapesResult) {
        for button in [helloButton, shapeButton] {
            button.configuration?.showsActivityIndicator = false
            button.configuration?.image = nil
        }
        // a shape response can change the v5 level; a rejected request leaves the meter as it was
        if result.tone == .ok, result.stage != .hello {
            installSignature = result.installSignature
            protectionView.show(ProtectionLevel(path: shapesPath, installSignature: installSignature))
        }
        stageView.show(result.stage)
        setCaption(nil)
        cardView.show(result)
        cardScroll.isHidden = false
        cardHidden.isActive = false
        layoutIfNeeded()
        cardScroll.setContentOffset(.zero, animated: false)
        cardView.alpha = 0
        UIView.animate(withDuration: 0.12) { self.cardView.alpha = 1 }
        // the card is a polite live region
        let announcement = [result.pill, result.title, result.body].compactMap { $0 }.joined(separator: ". ")
        UIAccessibility.post(notification: .announcement, argument: announcement)
    }

    private func setCaption(_ text: String?) {
        stageCaption.text = text
        stageCaption.isHidden = text == nil
        // keep room for the stage at its smallest size, and the caption when it shows
        stageAreaMinimum.constant = Theme.space6 + Theme.stageMinSize + Theme.space4 + (text == nil ? 0 : 30)
    }

    private func showToast(_ text: String) {
        toast.text = "  \(text)  "
        UIAccessibility.post(notification: .announcement, argument: text)
        toast.layer.removeAllAnimations()
        toast.alpha = 0
        UIView.animate(withDuration: 0.15, animations: { self.toast.alpha = 1 }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.5, options: [], animations: { self.toast.alpha = 0 })
        }
    }

    // MARK: - Layout

    private func setUp() {
        backgroundColor = Theme.canvas

        // the column is the full width on phones and 480pt wide, centred, on tablets
        let column = UIView()
        column.translatesAutoresizingMaskIntoConstraints = false
        addSubview(column)
        let fullWidth = column.widthAnchor.constraint(equalTo: safeAreaLayoutGuide.widthAnchor)
        fullWidth.priority = .defaultHigh
        NSLayoutConstraint.activate([
            column.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            column.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor),
            column.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            column.widthAnchor.constraint(lessThanOrEqualToConstant: Theme.columnWidth),
            column.widthAnchor.constraint(lessThanOrEqualTo: safeAreaLayoutGuide.widthAnchor),
            fullWidth,
        ])

        // header
        titleLabel.attributedText = NSAttributedString(string: "Shapes", attributes: [.kern: -0.4])
        titleLabel.accessibilityTraits = .header
        let header = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel, protectionView])
        header.axis = .vertical
        header.spacing = Theme.space1
        header.setCustomSpacing(Theme.space4, after: subtitleLabel)
        header.translatesAutoresizingMaskIntoConstraints = false

        // stage: the graphic and its caption, centred in the free space
        stageArea.translatesAutoresizingMaskIntoConstraints = false
        stageView.translatesAutoresizingMaskIntoConstraints = false
        stageCaption.textAlignment = .center
        let stageStack = UIStackView(arrangedSubviews: [stageView, stageCaption])
        stageStack.axis = .vertical
        stageStack.alignment = .center
        stageStack.spacing = Theme.space3
        stageStack.translatesAutoresizingMaskIntoConstraints = false
        stageArea.addSubview(stageStack)
        let preferredSize = stageView.heightAnchor.constraint(equalToConstant: Theme.stageSize)
        preferredSize.priority = .defaultLow
        stageAreaMinimum = stageArea.heightAnchor.constraint(greaterThanOrEqualToConstant: 0)
        NSLayoutConstraint.activate([
            stageView.widthAnchor.constraint(equalTo: stageView.heightAnchor),
            stageView.heightAnchor.constraint(lessThanOrEqualToConstant: Theme.stageSize),
            preferredSize,
            stageCaption.widthAnchor.constraint(lessThanOrEqualTo: stageArea.widthAnchor),
            stageStack.centerXAnchor.constraint(equalTo: stageArea.centerXAnchor),
            stageStack.centerYAnchor.constraint(equalTo: stageArea.centerYAnchor,
                                                constant: (Theme.space6 - Theme.space4) / 2),
            stageStack.topAnchor.constraint(greaterThanOrEqualTo: stageArea.topAnchor, constant: Theme.space6),
            stageStack.bottomAnchor.constraint(lessThanOrEqualTo: stageArea.bottomAnchor, constant: -Theme.space4),
            stageAreaMinimum,
        ])

        // result card, hidden until the first response; it scrolls when it is taller than the space left
        cardScroll.translatesAutoresizingMaskIntoConstraints = false
        cardScroll.alwaysBounceVertical = false
        cardScroll.isHidden = true
        cardScroll.addSubview(cardView)
        cardView.onCopy = { [weak self] in self?.showToast("Request ID copied") }
        let cardFits = cardScroll.heightAnchor.constraint(equalTo: cardView.heightAnchor)
        cardFits.priority = .defaultHigh
        cardHidden = cardScroll.heightAnchor.constraint(equalToConstant: 0)
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: cardScroll.contentLayoutGuide.topAnchor),
            cardView.bottomAnchor.constraint(equalTo: cardScroll.contentLayoutGuide.bottomAnchor),
            cardView.leadingAnchor.constraint(equalTo: cardScroll.contentLayoutGuide.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: cardScroll.contentLayoutGuide.trailingAnchor),
            cardView.widthAnchor.constraint(equalTo: cardScroll.frameLayoutGuide.widthAnchor),
            cardFits,
            cardHidden,
        ])

        // action bar, pinned to the bottom
        let actions = UIStackView(arrangedSubviews: [helloButton, shapeButton])
        actions.axis = .horizontal
        actions.distribution = .fillEqually
        actions.spacing = Theme.space3
        actions.translatesAutoresizingMaskIntoConstraints = false
        actions.heightAnchor.constraint(greaterThanOrEqualToConstant: Theme.buttonHeight).isActive = true

        // toast for "Request ID copied"
        toast.backgroundColor = Theme.actionPrimary
        toast.layer.cornerRadius = 14
        toast.layer.masksToBounds = true
        toast.textAlignment = .center
        toast.alpha = 0
        toast.isAccessibilityElement = false

        for view in [header, stageArea, cardScroll, actions, toast] {
            column.addSubview(view)
        }
        let gutter = Theme.space5
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: column.topAnchor, constant: gutter),
            header.leadingAnchor.constraint(equalTo: column.leadingAnchor, constant: gutter),
            header.trailingAnchor.constraint(equalTo: column.trailingAnchor, constant: -gutter),

            stageArea.topAnchor.constraint(equalTo: header.bottomAnchor),
            stageArea.leadingAnchor.constraint(equalTo: column.leadingAnchor, constant: gutter),
            stageArea.trailingAnchor.constraint(equalTo: column.trailingAnchor, constant: -gutter),

            cardScroll.topAnchor.constraint(equalTo: stageArea.bottomAnchor),
            cardScroll.leadingAnchor.constraint(equalTo: column.leadingAnchor, constant: gutter),
            cardScroll.trailingAnchor.constraint(equalTo: column.trailingAnchor, constant: -gutter),

            actions.topAnchor.constraint(equalTo: cardScroll.bottomAnchor, constant: gutter),
            actions.leadingAnchor.constraint(equalTo: column.leadingAnchor, constant: gutter),
            actions.trailingAnchor.constraint(equalTo: column.trailingAnchor, constant: -gutter),
            actions.bottomAnchor.constraint(equalTo: column.bottomAnchor, constant: -gutter),

            toast.centerXAnchor.constraint(equalTo: column.centerXAnchor),
            toast.bottomAnchor.constraint(equalTo: actions.topAnchor, constant: -Theme.space3),
            toast.heightAnchor.constraint(greaterThanOrEqualToConstant: 28),
        ])
        setCaption(nil)
    }

    // The spinner with reduce motion on: a full ring at 0.6 opacity in the button's text colour
    private static let stillSpinner: UIImage = UIGraphicsImageRenderer(size: CGSize(width: 16, height: 16)).image { _ in
        let ring = UIBezierPath(ovalIn: CGRect(x: 1, y: 1, width: 14, height: 14))
        ring.lineWidth = 2
        UIColor.black.withAlphaComponent(0.6).setStroke()
        ring.stroke()
    }.withRenderingMode(.alwaysTemplate)

    // "Say hello" is secondary and "Get shape" primary. While a request is in flight, the tapped button shows a
    // spinner before its label; both stay enabled and ViewController ignores their taps.
    private static func makeButton(title: String, primary: Bool) -> UIButton {
        var config = primary ? UIButton.Configuration.filled() : UIButton.Configuration.plain()
        config.title = title
        config.cornerStyle = .capsule
        config.imagePadding = Theme.space2
        config.titleLineBreakMode = .byTruncatingTail
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = Theme.button
            return attributes
        }
        if primary {
            config.baseBackgroundColor = Theme.actionPrimary
            config.baseForegroundColor = Theme.onActionPrimary
        } else {
            config.baseForegroundColor = Theme.ink
            config.background.backgroundColor = .clear
            config.background.strokeColor = Theme.lineStrong
            config.background.strokeWidth = 1.5
        }
        let button = UIButton(configuration: config)
        // pressed: 0.98 scale, with the platform's own highlight
        button.configurationUpdateHandler = { button in
            let pressed = button.isHighlighted && !Theme.reduceMotion
            UIView.animate(withDuration: 0.1) {
                button.transform = pressed ? CGAffineTransform(scaleX: 0.98, y: 0.98) : .identity
            }
        }
        return button
    }
}
