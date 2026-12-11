//
//  ContentView.swift
//  ShapesApp Watch App
//
//  Created by ivo liondov on 01/02/2024.
//

import SwiftUI
//*** UNCOMMENT THE LINE BELOW FOR APPROOV
//import ApproovURLSessionPackage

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
        //*** UNCOMMENT THE LINE BELOW TO USE APPROOV
        //try! ApproovService.initialize(config: "<enter-your-config-string-here>")
        
        //*** UNCOMMENT THE LINES BELOW FOR APPROOV USING INSTALLATION MESSAGE SIGNING
        //ApproovService.setServiceMutator(
        //    ApproovDefaultMessageSigning().setDefaultFactory(
        //        ApproovDefaultMessageSigning.generateDefaultSignatureParametersFactory()))

        //*** UNCOMMENT THE LINE BELOW FOR APPROOV USING SECRETS PROTECTION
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
