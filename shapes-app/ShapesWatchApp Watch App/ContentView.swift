//
//  ContentView.swift
//  ShapesApp Watch App
//
//  Created by ivo liondov on 01/02/2024.
//

import SwiftUI

// The watch app takes the same tutorial steps as ViewController.swift in the iOS app.

// *** STEP 4: UNCOMMENT THE LINE BELOW TO ADD APPROOV ***
//import ApproovURLSessionPackage

// *** STEP 6: COMMENT OUT THE LINE BELOW ***
var defaultSession = URLSession(configuration: .default)

// *** STEP 6: UNCOMMENT THE LINE BELOW TO SEND REQUESTS THROUGH APPROOV ***
//var defaultSession = ApproovURLSession(configuration: .default)

// STEP 7: change v1 to v3. STEP 8: change v3 to v5. STEP 9: change back to v1.
let currentShapesEndpoint = "v1"

// STEP 9: replace the API key with shapes_api_key_placeholder
let apiSecretKey = "yXClypapWNHIifHUWmBIyPFAm"

// Sent on every request in the X-Approov-Quickstart header
let quickstartID = "quickstart-ios-swift-urlsession/watch"

// The shapes endpoint:
//     /v1/ is unprotected
//     /v3/ uses protection with Approov
//     /v5/ additionally uses installation message signing
let shapesURL = URL(string: "https://shapes.approov.io/" + currentShapesEndpoint + "/shapes")!

// Makes the requests and reads the results (see ShapesClient.swift)
let shapesClient = ShapesClient(session: defaultSession, shapesURL: shapesURL, apiKey: apiSecretKey,
                                quickstartID: quickstartID)

struct ContentView: View {
    init() {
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
    }

    // The screen (see ShapesWatchScreen.swift)
    var body: some View {
        ShapesWatchScreen(client: shapesClient)
    }
}

#Preview {
    ContentView()
}
