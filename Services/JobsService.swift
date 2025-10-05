//
//  JobsService.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

final class JobsService {
    func fetchJob(id: String) async throws -> RenderJob {
        try await APIClient.shared.get("jobs/\(id)")
    }
}
