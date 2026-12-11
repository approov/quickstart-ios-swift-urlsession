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


// The Shapes screen on the watch: the stage, the status pill and the card title, with full-width buttons.
// ContentView.swift shows it and holds the Approov tutorial lines.

import SwiftUI

struct ShapesWatchScreen: View {
    let client: ShapesClient

    @State private var result: ShapesResult?
    @State private var loadingPath: String?
    @State private var loadingHello = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                StageView(graphic: loadingPath == nil ? (result?.stage ?? .idle) : .idle)
                    .frame(width: 72, height: 72)
                if let path = loadingPath {
                    caption("Calling \(path)…")
                } else if let result = result {
                    HStack(spacing: 6) {
                        Text(result.pill)
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundColor(Color("on-status"))
                            .lineLimit(1)
                            .padding(.horizontal, 7)
                            .frame(minHeight: 22)
                            .background(RoundedRectangle(cornerRadius: 6).fill(statusColor(result.tone)))
                        if let code = result.code {
                            Text(code)
                                .font(.system(size: 13, design: .monospaced))
                                .foregroundColor(Color("ink-faint"))
                                .lineLimit(1)
                        }
                    }
                    Text(result.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color("ink"))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    caption("Tap Get shape to call the API")
                }
                Button(action: sayHello) {
                    label("Say hello", loading: loadingPath != nil && loadingHello)
                }
                .buttonStyle(ShapesButtonStyle(primary: false))
                Button(action: getShape) {
                    label("Get shape", loading: loadingPath != nil && !loadingHello)
                }
                .buttonStyle(ShapesButtonStyle(primary: true))
            }
        }
        .background(Color("canvas").ignoresSafeArea())
    }

    private func sayHello() {
        if client.sayHello(completion: show) {
            loadingHello = true
            loadingPath = ShapesClient.helloURL.path
        }
    }

    private func getShape() {
        if client.getShape(completion: show) {
            loadingHello = false
            loadingPath = client.shapesURL.path
        }
    }

    private func show(_ result: ShapesResult) {
        loadingPath = nil
        self.result = result
    }

    private func caption(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundColor(Color("ink-muted"))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func label(_ title: String, loading: Bool) -> some View {
        HStack(spacing: 8) {
            if loading {
                if reduceMotion {
                    // with reduce motion on, a still ring takes the place of the spinning indicator
                    Circle()
                        .stroke(lineWidth: 2)
                        .opacity(0.6)
                        .frame(width: 14, height: 14)
                        .frame(width: 16, height: 16)
                } else {
                    ProgressView()
                        .frame(width: 16, height: 16)
                        .scaleEffect(0.6)
                }
            }
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, minHeight: 44)
    }

    private func statusColor(_ tone: ResultTone) -> Color {
        switch tone {
        case .ok: return Color("status-ok")
        case .error: return Color("status-error")
        case .network: return Color("status-network")
        }
    }
}

// Full-width, fully rounded buttons: "Get shape" is filled, "Say hello" has an outline
private struct ShapesButtonStyle: ButtonStyle {
    let primary: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(Color(primary ? "on-action-primary" : "ink"))
            .background(
                Capsule().fill(primary ? Color("action-primary") : Color.clear)
            )
            .overlay(
                Capsule().stroke(primary ? Color.clear : Color("line-strong"), lineWidth: 1.5)
            )
            .opacity(configuration.isPressed ? 0.8 : 1)
            // pressed: 0.98 scale, none with reduce motion on
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
    }
}

// The stage graphic, drawn on the 160 x 160 grid of the design
private struct StageView: View {
    let graphic: StageGraphic

    var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            let scale = side / 160
            ZStack {
                switch graphic {
                case .shape(let kind):
                    GridShape(scale: scale) { path in Self.shapePath(kind, &path) }
                        .fill(Color("shape-" + kind.rawValue))
                    if kind == .triangle {
                        GridShape(scale: scale) { path in Self.shapePath(kind, &path) }
                            .stroke(Color("shape-triangle"),
                                    style: StrokeStyle(lineWidth: 16 * scale, lineJoin: .round))
                    }
                case .hello:
                    GridShape(scale: scale) { $0.addEllipse(in: CGRect(x: 14, y: 14, width: 132, height: 132)) }
                        .stroke(Color("mark-ok"), lineWidth: 8 * scale)
                    GridShape(scale: scale) {
                        $0.move(to: CGPoint(x: 52, y: 82))
                        $0.addLine(to: CGPoint(x: 72, y: 102))
                        $0.addLine(to: CGPoint(x: 110, y: 62))
                    }
                    .stroke(Color("mark-ok"), style: StrokeStyle(lineWidth: 10 * scale, lineCap: .round, lineJoin: .round))
                default:
                    GridShape(scale: scale) {
                        $0.addRoundedRect(in: CGRect(x: 12, y: 12, width: 136, height: 136),
                                          cornerSize: CGSize(width: 24, height: 24))
                    }
                    .stroke(Color("stage-outline"),
                            style: StrokeStyle(lineWidth: 4 * scale, dash: [12 * scale, 10 * scale]))
                    if graphic == .rejected {
                        GridShape(scale: scale) {
                            $0.move(to: CGPoint(x: 58, y: 58)); $0.addLine(to: CGPoint(x: 102, y: 102))
                            $0.move(to: CGPoint(x: 102, y: 58)); $0.addLine(to: CGPoint(x: 58, y: 102))
                        }
                        .stroke(Color("mark-error"), style: StrokeStyle(lineWidth: 10 * scale, lineCap: .round))
                    } else if graphic == .noResponse {
                        GridShape(scale: scale) { $0.move(to: CGPoint(x: 80, y: 50)); $0.addLine(to: CGPoint(x: 80, y: 92)) }
                            .stroke(Color("mark-network"), style: StrokeStyle(lineWidth: 10 * scale, lineCap: .round))
                        GridShape(scale: scale) { $0.addEllipse(in: CGRect(x: 74, y: 106, width: 12, height: 12)) }
                            .fill(Color("mark-network"))
                    }
                }
            }
            .frame(width: side, height: side)
        }
        .accessibilityElement()
        .accessibilityLabel(graphic.accessibilityLabel)
        .accessibilityAddTraits(.isImage)
    }

    static func shapePath(_ kind: ShapeKind, _ path: inout Path) {
        switch kind {
        case .circle:
            path.addEllipse(in: CGRect(x: 8, y: 8, width: 144, height: 144))
        case .square:
            path.addRoundedRect(in: CGRect(x: 12, y: 12, width: 136, height: 136), cornerSize: CGSize(width: 24, height: 24))
        case .rectangle:
            path.addRoundedRect(in: CGRect(x: 4, y: 38, width: 152, height: 84), cornerSize: CGSize(width: 18, height: 18))
        case .triangle:
            path.move(to: CGPoint(x: 80, y: 18))
            path.addLine(to: CGPoint(x: 148, y: 136))
            path.addLine(to: CGPoint(x: 12, y: 136))
            path.closeSubpath()
        }
    }
}

// A path drawn on the 160 x 160 grid, scaled to the stage
private struct GridShape: Shape {
    let scale: CGFloat
    let build: (inout Path) -> Void

    func path(in rect: CGRect) -> Path {
        var path = Path()
        build(&path)
        return path.applying(CGAffineTransform(scaleX: scale, y: scale))
    }
}
