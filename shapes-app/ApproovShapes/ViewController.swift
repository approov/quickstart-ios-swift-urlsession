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

import UIKit

//*** UNCOMMENT THE LINE BELOW FOR APPROOV
//import ApproovURLSessionPackage

class ViewController: UIViewController {
    @IBOutlet weak var statusImageView: UIImageView!
    @IBOutlet weak var statusTextView: UILabel!
    
    //*** COMMENT THE LINE BELOW IF USING APPROOV
    var defaultSession = URLSession(configuration: .default)
    
    //*** UNCOMMENT THE LINE BELOW FOR APPROOV
    //var defaultSession = ApproovURLSession(configuration: .default)
    
    //*** COMMENT THE LINE BELOW TO USE APPROOV API PROTECTION
    let currentShapesEndpoint = "v1"
    
    //*** UNCOMMENT THE LINE BELOW TO USE APPROOV API PROTECTION
    //let currentShapesEndpoint = "v3"

    //*** UNCOMMENT THE LINE BELOW FOR APPROOV USING INSTALLATION MESSAGE SIGNING
    //let currentShapesEndpoint = "v5"

    //*** COMMENT THE LINE BELOW FOR APPROOV USING SECRETS PROTECTION
    let apiSecretKey = "yXClypapWNHIifHUWmBIyPFAm"
    
    //*** UNCOMMENT THE LINE BELOW FOR APPROOV USING SECRETS PROTECTION
    //let apiSecretKey = "shapes_api_key_placeholder"

    // Sent on every request so the Shapes API can count each quickstart
    let quickstartHeader = "X-Approov-Quickstart"
    let quickstartID = "quickstart-ios-swift-urlsession"
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        //*** UNCOMMENT THE LINE BELOW TO USE APPROOV
        //try! ApproovService.initialize(config: "<enter-your-config-string-here>")

        //*** UNCOMMENT THE LINE BELOW FOR APPROOV USING SECRETS PROTECTION
        //ApproovService.addSubstitutionHeader(header: "Api-Key", prefix: nil)

        //*** UNCOMMENT THE LINES BELOW FOR APPROOV USING INSTALLATION MESSAGE SIGNING
        //ApproovService.setServiceMutator(
        //    ApproovDefaultMessageSigning().setDefaultFactory(
        //        ApproovDefaultMessageSigning.generateDefaultSignatureParametersFactory()))
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    // Check hello endpoint
    @IBAction func checkHello() {
        DispatchQueue.main.async {
            self.statusImageView.image = UIImage(named: "approov")
            self.statusTextView.text = "Checking connectivity..."
        }
        let helloURL = URL(string: "https://shapes.approov.io/hello")!
        var request = URLRequest(url: helloURL)
        request.setValue(apiSecretKey, forHTTPHeaderField: "Api-Key")
        request.setValue(quickstartID, forHTTPHeaderField: quickstartHeader)
        let task = defaultSession.dataTask(with: request) { (data, response, error) in
            let message: String
            let image: UIImage?
            
            // analyze response
            if (error == nil) {
                if let httpResponse = response as? HTTPURLResponse {
                    let code = httpResponse.statusCode
                    if code == 200 {
                        // successful http response
                        message = "\(code): OK"
                        image = UIImage(named: "hello")
                    } else {
                        // unexpected http response
                        let reason = HTTPURLResponse.localizedString(forStatusCode: code)
                        message = "\(code): \(reason)"
                        image = UIImage(named: "confused")
                    }
                } else {
                    // not an http response
                    message = "Not an HTTP response"
                    image = UIImage(named: "confused")
                }
            } else {
                // other networking failure
                message = "Networking error: \(error!.localizedDescription)"
                image = UIImage(named: "confused")
            }
            
            NSLog("\(helloURL): \(message)")
            
            // Display the image on screen using the main queue
            DispatchQueue.main.async {
                self.statusImageView.image = image
                self.statusTextView.text = message
            }
        }
        
        task.resume()
    }
    
    
    // Check Approov-protected shapes endpoint
    @IBAction func checkShape() {
        DispatchQueue.main.async {
            self.statusImageView.image = UIImage(named: "approov")
            self.statusTextView.text = "Checking app authenticity..."
        }
        let shapesURL = URL(string: "https://shapes.approov.io/" + currentShapesEndpoint + "/shapes")!
        var request = URLRequest(url: shapesURL)
        request.setValue(apiSecretKey, forHTTPHeaderField: "Api-Key")
        request.setValue(quickstartID, forHTTPHeaderField: quickstartHeader)
        let task = defaultSession.dataTask(with: request) { (data, response, error) in
            var message: String
            let image: UIImage?
            
            // analyze response
            if (error == nil) {
                if let httpResponse = response as? HTTPURLResponse {
                    let code = httpResponse.statusCode
                    if code == 200 {
                        // successful http response
                        message = "\(code)"
                        // unmarshal the JSON response
                        do {
                            let jsonObject = try JSONSerialization.jsonObject(with: data!, options: [])
                            let jsonDict = jsonObject as? [String: Any]
                            message = (jsonDict!["status"] as! String)
                            let shape = (jsonDict!["shape"] as? String)!.lowercased()
                            switch shape {
                            case "circle":
                                image = UIImage(named: "Circle")
                            case "rectangle":
                                image = UIImage(named: "Rectangle")
                            case "square":
                                image = UIImage(named: "Square")
                            case "triangle":
                                image = UIImage(named: "Triangle")
                            default:
                                message = "\(code): unknown shape '\(shape)'"
                                image = UIImage(named: "confused")
                            }
                        } catch {
                            message = "\(code): Invalid JSON from Shapes response"
                            image = UIImage(named: "confused")
                        }
                    } else {
                        // unexpected http response
                        let reason = HTTPURLResponse.localizedString(forStatusCode: code)
                        message = "\(code): \(reason)"
                        image = UIImage(named: "confused")
                    }
                } else {
                    // not an http response
                    message = "Not an HTTP response"
                    image = UIImage(named: "confused")
                }
            } else {
                // other networking failure
                message = "Networking error: \(error!.localizedDescription)"
                image = UIImage(named: "confused")
            }
            
            NSLog("\(shapesURL): \(message)")

            // Display the image on screen using the main queue
            DispatchQueue.main.async {
                self.statusImageView.image = image
                self.statusTextView.text = message
            }
        }
    
        task.resume()
    }
}
