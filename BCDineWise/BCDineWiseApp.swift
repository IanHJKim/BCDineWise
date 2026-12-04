//
//  BCDineWiseApp.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI
import SwiftData
import FirebaseCore

@main
struct BCDineWiseApp: App {

    init() {
            FirebaseApp.configure()
            print(URL.applicationSupportDirectory.path(percentEncoded: false))
        }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: WatchedDish.self)
        }
    }
}
