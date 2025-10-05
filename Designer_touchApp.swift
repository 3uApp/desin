//
//  Designer_touchApp.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import SwiftUI

@main
struct Designer_touchApp: App {
    @StateObject private var jobsStore = MockJobsStore.shared
    @StateObject private var creditStore = CreditStore.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(jobsStore)
                .environmentObject(creditStore)
        }
    }
}
