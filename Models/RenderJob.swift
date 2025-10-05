//
//  RenderJob.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

enum JobStatus: String, Codable {
    case queued, running, done, failed
}

struct RenderJob: Identifiable, Codable {
    let id: String
    let userId: String
    let templateId: String
    let params: [String: String]

    // قابلة للتحديث أثناء عمر الـ Job
    var status: JobStatus
    var progress: Double?          // 0.0 ... 1.0
    var providerJobId: String?
    var outputURL: String?
    var errorMessage: String?
    var createdAt: Date
    var updatedAt: Date
}
