//
//  JobsViewModel.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

@MainActor
final class JobsViewModel: ObservableObject {
    @Published var jobs: [RenderJob] = []

    private var store = MockJobsStore.shared

    init() {
        // اربط jobs مباشرة مع الـ store
        store.$jobs.assign(to: &$jobs)
    }
}
