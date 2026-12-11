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

    // Sent on every request in the X-Approov-Quickstart header
    let quickstartID = "quickstart-ios-swift-urlsession"

    // Makes the requests and reads the results (see ShapesClient.swift)
    lazy var shapesClient = ShapesClient(
        session: defaultSession,
        shapesURL: URL(string: "https://shapes.approov.io/" + currentShapesEndpoint + "/shapes")!,
        apiKey: apiSecretKey,
        quickstartID: quickstartID)
    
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

        // Set up the screen
        shapesView.configure(subtitle: "Swift · URLSession", shapesPath: shapesClient.shapesURL.path)
        shapesView.helloButton.addTarget(self, action: #selector(checkHello), for: .touchUpInside)
        shapesView.shapeButton.addTarget(self, action: #selector(checkShape), for: .touchUpInside)
    }

    // The screen, from Main.storyboard (see ShapesView.swift)
    var shapesView: ShapesView { return view as! ShapesView }

    // Check hello endpoint
    @objc func checkHello() {
        let started = shapesClient.sayHello { result in
            self.shapesView.show(result)
        }
        if started {
            shapesView.showLoading(path: ShapesClient.helloURL.path, from: shapesView.helloButton)
        }
    }

    // Check Approov-protected shapes endpoint
    @objc func checkShape() {
        let started = shapesClient.getShape { result in
            self.shapesView.show(result)
        }
        if started {
            shapesView.showLoading(path: shapesClient.shapesURL.path, from: shapesView.shapeButton)
        }
    }
}
