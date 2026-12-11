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

// *** STEP 4: UNCOMMENT THE LINE BELOW TO ADD APPROOV ***
//import ApproovURLSessionPackage

class ViewController: UIViewController {
    // *** STEP 6: COMMENT OUT THE LINE BELOW ***
    var defaultSession = URLSession(configuration: .default)

    // *** STEP 6: UNCOMMENT THE LINE BELOW TO SEND REQUESTS THROUGH APPROOV ***
    //var defaultSession = ApproovURLSession(configuration: .default)

    // STEP 7: change v1 to v3. STEP 8: change v3 to v5. STEP 9: change back to v1.
    let currentShapesEndpoint = "v1"

    // STEP 9: replace the API key with shapes_api_key_placeholder
    let apiSecretKey = "yXClypapWNHIifHUWmBIyPFAm"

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
        
        // *** STEP 4: UNCOMMENT THE LINE BELOW AND ADD YOUR CONFIG STRING ***
        //try! ApproovService.initialize(config: "<enter-your-config-string-here>")

        // *** STEP 5: UNCOMMENT THE LINE BELOW AND ADD YOUR DEV KEY ***
        #if DEBUG
        //ApproovService.setDevKey(devKey: "<enter-your-dev-key-here>")
        #endif

        // *** STEP 8: UNCOMMENT THE LINES BELOW TO SIGN EACH REQUEST ***
        //ApproovService.setServiceMutator(
        //    ApproovDefaultMessageSigning().setDefaultFactory(
        //        ApproovDefaultMessageSigning.generateDefaultSignatureParametersFactory()))

        // *** STEP 9: UNCOMMENT THE LINE BELOW TO PROTECT THE API KEY ***
        //ApproovService.addSubstitutionHeader(header: "Api-Key", prefix: nil)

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
