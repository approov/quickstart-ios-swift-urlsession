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

// Calls the Shapes API and turns each response or error into a ShapesResult for the screen. The iOS app and the
// watch app share this file. You do not need to change it to add Approov: the tutorial steps are in
// ViewController.swift and ContentView.swift.

import Foundation
// Once the Approov package is added to the target, Approov errors are shown with their own explanation
#if canImport(ApproovURLSessionPackage)
import ApproovURLSessionPackage
#endif

// The four shapes the API returns
enum ShapeKind: String, CaseIterable {
    case circle, square, triangle, rectangle

    var name: String { rawValue.prefix(1).uppercased() + rawValue.dropFirst() }
}

// The graphic in the middle of the screen
enum StageGraphic: Equatable {
    case idle               // dashed outline, before the first request and while loading
    case hello              // tick
    case rejected           // dashed outline and a cross
    case noResponse         // dashed outline and "!"
    case shape(ShapeKind)   // the shape in its colour
    case unknownShape       // dashed outline, for a shape the app does not know

    var accessibilityLabel: String {
        switch self {
        case .idle: return "No shape yet"
        case .hello: return "Connected"
        case .rejected: return "Request rejected"
        case .noResponse: return "No response"
        case .shape(let kind): return kind.name
        case .unknownShape: return "Unknown shape"
        }
    }
}

// The colour of the status pill
enum ResultTone {
    case ok, error, network
}

// What the screen shows for one request
struct ShapesResult {
    var stage: StageGraphic
    var pill: String                // HTTP status, "Not sent" or "No response"
    var tone: ResultTone
    var code: String? = nil         // error.code from the API
    var title: String
    var body: String? = nil
    var hint: String? = nil         // shown under "What to check"
    var requestID: String? = nil
    var installSignature: String? = nil // message_signature.install from a shape response
    var logStatus: String           // HTTP status, "not-sent" or "no-response"
}

final class ShapesClient {
    static let helloURL = URL(string: "https://shapes.approov.io/hello")!
    static let quickstartHeader = "X-Approov-Quickstart"
    static let timeout: TimeInterval = 15

    let session: URLSession
    let shapesURL: URL
    let apiKey: String
    let quickstartID: String

    // true while a request is in flight; only read and written on the main queue
    private(set) var isBusy = false

    init(session: URLSession, shapesURL: URL, apiKey: String, quickstartID: String) {
        self.session = session
        self.shapesURL = shapesURL
        self.apiKey = apiKey
        self.quickstartID = quickstartID
    }

    // Calls /hello. Returns false and does nothing while another request is in flight.
    @discardableResult
    func sayHello(completion: @escaping (ShapesResult) -> Void) -> Bool {
        return send(ShapesClient.helloURL, isHello: true, completion: completion)
    }

    // Calls the configured shapes URL. Returns false and does nothing while another request is in flight.
    @discardableResult
    func getShape(completion: @escaping (ShapesResult) -> Void) -> Bool {
        return send(shapesURL, isHello: false, completion: completion)
    }

    private func send(_ url: URL, isHello: Bool, completion: @escaping (ShapesResult) -> Void) -> Bool {
        guard !isBusy else { return false }
        isBusy = true
        var request = URLRequest(url: url)
        request.timeoutInterval = ShapesClient.timeout
        request.setValue(apiKey, forHTTPHeaderField: "Api-Key")
        request.setValue(quickstartID, forHTTPHeaderField: ShapesClient.quickstartHeader)
        let task = session.dataTask(with: request) { data, response, error in
            let result: ShapesResult
            if let error = error {
                result = ShapesClient.result(for: error)
            } else if let http = response as? HTTPURLResponse {
                result = ShapesClient.result(for: http, data: data, isHello: isHello)
            } else {
                result = ShapesClient.noResponse(message: "The response was not an HTTP response.")
            }
            NSLog("%@", ShapesClient.logLine(path: url.path, result: result))
            DispatchQueue.main.async {
                self.isBusy = false
                completion(result)
            }
        }
        task.resume()
        return true
    }

    // One line per result, for support tickets: Shapes GET /v3/shapes 400 token_missing <request ID>
    static func logLine(path: String, result: ShapesResult) -> String {
        return "Shapes GET \(path) \(result.logStatus) \(result.code ?? "-") \(result.requestID ?? "-")"
    }

    // MARK: - Responses

    static func result(for http: HTTPURLResponse, data: Data?, isHello: Bool) -> ShapesResult {
        let status = http.statusCode
        // Every response except /hello is JSON. A body that is not JSON counts as having no error object.
        let json = data.flatMap { try? JSONSerialization.jsonObject(with: $0) } as? [String: Any]
        let error = json?["error"] as? [String: Any]
        let requestID = nonEmpty(error?["request_id"] as? String)
            ?? nonEmpty(http.value(forHTTPHeaderField: "X-Request-ID"))
        let code = nonEmpty(error?["code"] as? String)
        let pill = String(status)

        if (200...299).contains(status) {
            if isHello {
                return ShapesResult(stage: .hello, pill: pill, tone: .ok, title: "Connected",
                                    body: "The app reached shapes.approov.io.", requestID: requestID, logStatus: pill)
            }
            let shape = json?["shape"] as? String
            let install = (json?["message_signature"] as? [String: Any])?["install"] as? String
            if let shape = shape, let kind = ShapeKind(rawValue: shape.lowercased()) {
                return ShapesResult(stage: .shape(kind), pill: pill, tone: .ok, title: kind.name,
                                    body: json?["status"] as? String, requestID: requestID,
                                    installSignature: install, logStatus: pill)
            }
            return ShapesResult(stage: .unknownShape, pill: pill, tone: .ok, title: shape ?? "",
                                body: "Unknown shape", requestID: requestID, installSignature: install, logStatus: pill)
        }

        if status >= 500 {
            return ShapesResult(stage: .rejected, pill: pill, tone: .error, code: code, title: "The server failed",
                                hint: "Try again. If it keeps failing, send the request ID to Approov support.",
                                requestID: requestID, logStatus: pill)
        }

        if let error = error {
            let reason = nonEmpty(error["reason"] as? String) ?? "Request rejected"
            return ShapesResult(stage: .rejected, pill: pill, tone: .error, code: code,
                                title: reason.prefix(1).uppercased() + reason.dropFirst(),
                                hint: nonEmpty(error["hint"] as? String), requestID: requestID, logStatus: pill)
        }
        return ShapesResult(stage: .rejected, pill: pill, tone: .error,
                            title: nonEmpty(json?["status"] as? String) ?? "Request rejected",
                            hint: "Check that the URL is https://shapes.approov.io and nothing between the app and the API blocks the request.",
                            requestID: requestID, logStatus: pill)
    }

    // MARK: - Errors

    static func result(for error: Error) -> ShapesResult {
        #if canImport(ApproovURLSessionPackage)
        if let approovError = error as? ApproovError {
            return result(for: approovError)
        }
        #endif
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain {
            switch nsError.code {
            case NSURLErrorServerCertificateUntrusted, NSURLErrorServerCertificateHasBadDate,
                 NSURLErrorServerCertificateHasUnknownRoot, NSURLErrorServerCertificateNotYetValid:
                // the pinning check, or the platform's own certificate check, refused the connection
                return pinning(message: nsError.localizedDescription)
            case NSURLErrorTimedOut:
                return noResponse(message: "The request timed out after \(Int(timeout)) seconds.")
            default:
                break
            }
        }
        return noResponse(message: nsError.localizedDescription)
    }

    #if canImport(ApproovURLSessionPackage)
    static func result(for error: ApproovError) -> ShapesResult {
        switch error {
        case let .rejectionError(message, arc, reasons):
            var hint = "ARC: \(arc)."
            if !reasons.isEmpty {
                hint += " Rejection reasons: \(reasons)."
            }
            hint += " Send the ARC to Approov support to find out why."
            return notSent(stage: .rejected, tone: .error, title: "The device failed Approov's checks",
                           body: message, hint: hint)
        case let .networkingError(message):
            return notSent(stage: .noResponse, tone: .network, title: "Approov couldn't reach its service",
                           body: message, hint: "Check that the device is online, then try again.")
        case let .pinningError(message):
            return pinning(message: message)
        case let .initializationFailure(message), let .configurationError(message), let .permanentError(message):
            return notSent(stage: .rejected, tone: .error, title: "Approov isn't set up correctly", body: message,
                           hint: "Check the Approov setup steps in this quickstart's README: the config string, and that the SDK starts before the first request.")
        }
    }
    #endif

    static func pinning(message: String) -> ShapesResult {
        return notSent(stage: .rejected, tone: .error, title: "The connection failed Approov's pinning check",
                       body: message,
                       hint: "A proxy such as Charles or mitmproxy is intercepting the traffic, or the API's certificate changed. Turn the proxy off and try again.")
    }

    static func notSent(stage: StageGraphic, tone: ResultTone, title: String, body: String, hint: String) -> ShapesResult {
        return ShapesResult(stage: stage, pill: "Not sent", tone: tone, title: title, body: body, hint: hint,
                            logStatus: "not-sent")
    }

    static func noResponse(message: String) -> ShapesResult {
        return ShapesResult(stage: .noResponse, pill: "No response", tone: .network, title: "Couldn't reach the server",
                            body: message,
                            hint: "Check that the device is online and the URL is https://shapes.approov.io. A proxy can also cause this.",
                            logStatus: "no-response")
    }

    private static func nonEmpty(_ value: String?) -> String? {
        guard let value = value, !value.isEmpty else { return nil }
        return value
    }
}
