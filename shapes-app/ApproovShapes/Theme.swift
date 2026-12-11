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


// The colours, type and sizes of the Shapes screen. Colours are the colour sets in Assets.xcassets/Colors,
// each with a light and a dark value.

import UIKit

enum Theme {
    // MARK: Colours

    static let canvas = color("canvas")
    static let surface = color("surface")
    static let surfaceSunken = color("surface-sunken")
    static let line = color("line")
    static let lineStrong = color("line-strong")
    static let ink = color("ink")
    static let inkMuted = color("ink-muted")
    static let inkFaint = color("ink-faint")
    static let stageOutline = color("stage-outline")
    static let markOK = color("mark-ok")
    static let markError = color("mark-error")
    static let markNetwork = color("mark-network")
    static let onStatus = color("on-status")
    static let actionPrimary = color("action-primary")
    static let onActionPrimary = color("on-action-primary")

    static func shape(_ kind: ShapeKind) -> UIColor {
        return color("shape-" + kind.rawValue)
    }

    static func status(_ tone: ResultTone) -> UIColor {
        switch tone {
        case .ok: return color("status-ok")
        case .error: return color("status-error")
        case .network: return color("status-network")
        }
    }

    private static func color(_ name: String) -> UIColor {
        return UIColor(named: name) ?? .systemPink
    }

    // MARK: Space and size

    static let space1: CGFloat = 4
    static let space2: CGFloat = 8
    static let space3: CGFloat = 12
    static let space4: CGFloat = 16
    static let space5: CGFloat = 20
    static let space6: CGFloat = 24
    static let radiusSmall: CGFloat = 6
    static let radiusMedium: CGFloat = 12
    static let radiusLarge: CGFloat = 16
    static let buttonHeight: CGFloat = 52
    static let stageSize: CGFloat = 168
    static let stageMinSize: CGFloat = 88
    static let columnWidth: CGFloat = 480

    // MARK: Type

    // System font that scales with the user's text size
    static func font(_ size: CGFloat, _ weight: UIFont.Weight = .regular,
                     _ style: UIFont.TextStyle = .body) -> UIFont {
        return UIFontMetrics(forTextStyle: style).scaledFont(for: .systemFont(ofSize: size, weight: weight))
    }

    // Monospaced system font that scales with the user's text size
    static func mono(_ size: CGFloat, _ weight: UIFont.Weight = .regular) -> UIFont {
        return UIFontMetrics(forTextStyle: .footnote).scaledFont(for: .monospacedSystemFont(ofSize: size, weight: weight))
    }

    static var title: UIFont { font(28, .semibold, .largeTitle) }
    static var subtitle: UIFont { font(15, .regular, .subheadline) }
    static var cardTitle: UIFont { font(17, .semibold, .headline) }
    static var body: UIFont { font(15, .regular, .body) }
    static var caption: UIFont { font(13, .regular, .footnote) }
    static var captionStrong: UIFont { font(13, .semibold, .footnote) }
    static var button: UIFont { font(17, .semibold, .headline) }
    static var code: UIFont { mono(13) }
    static var pill: UIFont { mono(13, .semibold) }
    static var path: UIFont { mono(12) }

    // A label that follows the user's text size
    static func label(_ font: UIFont, _ color: UIColor, lines: Int = 0) -> UILabel {
        let label = UILabel()
        label.font = font
        label.textColor = color
        label.numberOfLines = lines
        label.adjustsFontForContentSizeCategory = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }

    // Whether animations should be reduced
    static var reduceMotion: Bool { UIAccessibility.isReduceMotionEnabled }
}
