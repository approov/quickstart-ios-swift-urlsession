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


// The result card: status pill and error code, title, body, "What to check" hint and request ID.

import UIKit

final class ResultCardView: UIView {
    // Called when the request ID is copied
    var onCopy: (() -> Void)?

    private let pill = PillLabel()
    private let codeLabel = Theme.label(Theme.code, Theme.inkFaint)
    private let titleLabel = Theme.label(Theme.cardTitle, Theme.ink)
    private let bodyLabel = Theme.label(Theme.body, Theme.inkMuted)
    private let hintView = UIView()
    private let hintRule = UIView()
    private let hintLabel = Theme.label(Theme.body, Theme.inkMuted)
    private let footer = UIStackView()
    private let requestLabel = Theme.label(Theme.code, Theme.inkFaint, lines: 1)
    private let copyButton = CopyButton()
    private let stack = UIStackView()
    private var requestID: String?

    override init(frame: CGRect) {
        super.init(frame: frame)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = Theme.surface
        layer.cornerRadius = Theme.radiusLarge
        layer.borderWidth = 1
        updateBorder()

        // the pill and code sit at the left; the spacer takes the rest of the row
        let spacer = UIView()
        spacer.setContentHuggingPriority(.init(1), for: .horizontal)
        codeLabel.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        let meta = UIStackView(arrangedSubviews: [pill, codeLabel, spacer])
        meta.axis = .horizontal
        meta.alignment = .center
        meta.spacing = Theme.space2

        // the hint sits under a hairline, labelled "What to check"
        let hintTitle = Theme.label(Theme.captionStrong, Theme.ink)
        hintTitle.text = "What to check"
        hintRule.backgroundColor = Theme.line
        hintRule.translatesAutoresizingMaskIntoConstraints = false
        hintView.translatesAutoresizingMaskIntoConstraints = false
        hintView.addSubview(hintRule)
        hintView.addSubview(hintTitle)
        hintView.addSubview(hintLabel)
        NSLayoutConstraint.activate([
            hintRule.topAnchor.constraint(equalTo: hintView.topAnchor),
            hintRule.leadingAnchor.constraint(equalTo: hintView.leadingAnchor),
            hintRule.trailingAnchor.constraint(equalTo: hintView.trailingAnchor),
            hintRule.heightAnchor.constraint(equalToConstant: 1),
            hintTitle.topAnchor.constraint(equalTo: hintRule.bottomAnchor, constant: Theme.space3),
            hintTitle.leadingAnchor.constraint(equalTo: hintView.leadingAnchor),
            hintTitle.trailingAnchor.constraint(equalTo: hintView.trailingAnchor),
            hintLabel.topAnchor.constraint(equalTo: hintTitle.bottomAnchor, constant: Theme.space1),
            hintLabel.leadingAnchor.constraint(equalTo: hintView.leadingAnchor),
            hintLabel.trailingAnchor.constraint(equalTo: hintView.trailingAnchor),
            hintLabel.bottomAnchor.constraint(equalTo: hintView.bottomAnchor),
        ])

        copyButton.addTarget(self, action: #selector(copyRequestID), for: .touchUpInside)
        footer.addArrangedSubview(requestLabel)
        footer.addArrangedSubview(copyButton)
        footer.axis = .horizontal
        footer.alignment = .center
        footer.spacing = Theme.space2

        [meta, titleLabel, bodyLabel, hintView, footer].forEach { stack.addArrangedSubview($0) }
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = Theme.space2
        stack.setCustomSpacing(Theme.space3, after: bodyLabel)
        stack.setCustomSpacing(Theme.space3, after: hintView)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: Theme.space4),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Theme.space4),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Theme.space4),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Theme.space4),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    func show(_ result: ShapesResult) {
        pill.text = result.pill
        pill.backgroundColor = Theme.status(result.tone)
        pill.accessibilityLabel = Int(result.pill) != nil ? "Status \(result.pill)" : result.pill
        codeLabel.text = result.code
        codeLabel.isHidden = result.code == nil
        titleLabel.text = result.title
        bodyLabel.text = result.body
        bodyLabel.isHidden = result.body == nil
        hintLabel.text = result.hint
        hintView.isHidden = result.hint == nil
        // the title is spaced from a hint by space-3 when there is no body
        stack.setCustomSpacing(result.body == nil ? Theme.space3 : Theme.space2, after: titleLabel)
        requestID = result.requestID
        footer.isHidden = result.requestID == nil
        if let id = result.requestID {
            requestLabel.text = "Request " + String(id.prefix(8))
            requestLabel.accessibilityLabel = "Request " + String(id.prefix(8))
        }
    }

    @objc private func copyRequestID() {
        guard let id = requestID else { return }
        UIPasteboard.general.string = id
        onCopy?()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateBorder()
    }

    private func updateBorder() {
        layer.borderColor = Theme.line.resolvedColor(with: traitCollection).cgColor
    }
}

// The status pill: the HTTP status, "Not sent" or "No response" on the status colour. It never wraps.
private final class PillLabel: UILabel {
    override init(frame: CGRect) {
        super.init(frame: frame)
        font = Theme.pill
        adjustsFontForContentSizeCategory = true
        textColor = Theme.onStatus
        textAlignment = .center
        numberOfLines = 1
        layer.cornerRadius = Theme.radiusSmall
        layer.masksToBounds = true
        setContentHuggingPriority(.defaultHigh, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + 14, height: max(22, size.height + 6))
    }
}

// The copy button: 36pt to see, 44pt to touch
private final class CopyButton: UIButton {
    override init(frame: CGRect) {
        super.init(frame: frame)
        setImage(UIImage(systemName: "doc.on.doc",
                         withConfiguration: UIImage.SymbolConfiguration(pointSize: 15, weight: .medium)), for: .normal)
        tintColor = Theme.ink
        backgroundColor = Theme.surfaceSunken
        layer.cornerRadius = Theme.radiusMedium
        accessibilityLabel = "Copy request ID"
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: 36),
            heightAnchor.constraint(equalToConstant: 36),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return bounds.insetBy(dx: -4, dy: -4).contains(point)
    }

    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.6 : 1 }
    }
}
