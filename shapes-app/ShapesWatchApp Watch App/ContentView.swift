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
    
    init(mImage: String, mText: String) {
        self.mImage = mImage
        self.mText = mText
        //*** UNCOMMENT THE LINE BELOW TO USE APPROOV
        //try! ApproovService.initialize(config: "<enter-your-config-string-here>")
        
        //*** UNCOMMENT THE LINES BELOW FOR APPROOV USING INSTALLATION MESSAGE SIGNING
        //ApproovService.setServiceMutator(
        //    ApproovDefaultMessageSigning().setDefaultFactory(
        //        ApproovDefaultMessageSigning.generateDefaultSignatureParametersFactory()))

        //*** UNCOMMENT THE LINE BELOW FOR APPROOV USING SECRETS PROTECTION
        //ApproovService.addSubstitutionHeader(header: "Api-Key", prefix: nil)
    }
    
    @State var mImage: String
    @State var mText: String
    var body: some View {
        VStack {
            Image(mImage, bundle: nil)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200) // Adjust the maxHeight as needed
                            .foregroundStyle(.tint)
            Text(mText)
                .multilineTextAlignment(.center) // Set alignment as needed
                                .lineLimit(nil) // Allow multiline text
            Spacer(minLength: 10)
            HStack {
                Button("Hello", action: {
                    sayHello()
                })
                Spacer()
                Button("Shape", action: {
                    getShape()
                })
            }
        }
        .padding()
        .background(LinearGradient(gradient: Gradient(colors: [Color.cyan.opacity(0.9), Color.cyan.opacity(0.5)]), startPoint: .top, endPoint: .bottom)) // Red gradient background for HStack
    }
    
    // Check hello endpoint
    func sayHello() {
        shapesClient.sayHello { result in
            show(result)
        }
    }

    // Get a shape
    func getShape() {
        let started = shapesClient.getShape { result in
            show(result)
        }
        if started {
            mImage = "approov"
            mText = "Checking app ..."
        }
    }

    // Show the result of a request
    func show(_ result: ShapesResult) {
        switch result.stage {
        case .hello:
            mImage = "hello"
        case .shape(let kind):
            mImage = kind.name
        default:
            mImage = "confused"
        }
        mText = "\(result.pill): \(result.title)"
    }
} // Struct

#Preview {
    ContentView(mImage: "approov", mText: "Get Shape")
}
