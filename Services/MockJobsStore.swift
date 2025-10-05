//
//  MockJobsStore.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation
import AVFoundation

@MainActor
final class MockJobsStore: ObservableObject {
    static let shared = MockJobsStore()

    @Published private(set) var jobs: [RenderJob] = []
    @Published var pendingJobId: String?

    private let persistenceKey = "mock_jobs_store_v1"

    private init() {
        loadJobs()
    }

    // MARK: - Create

    @discardableResult
    func createJob(templateId: String,
                   params: [String: String],
                   onComplete: ((Bool) -> Void)? = nil) -> RenderJob {
        let job = RenderJob(
            id: UUID().uuidString.uppercased(),
            userId: "local-user",
            templateId: templateId,
            params: params,
            status: .queued,
            progress: 0.0,
            providerJobId: nil,
            outputURL: nil,
            errorMessage: nil,
            createdAt: Date(),
            updatedAt: Date()
        )

        jobs.insert(job, at: 0)
        saveJobs()
        simulateProgress(for: job.id, onComplete: onComplete)
        return job
    }

    // MARK: - Progress Simulation

    private func simulateProgress(for jobId: String, onComplete: ((Bool) -> Void)?) {
        Task {
            // تقدّم مزيّف
            for step in 1...10 {
                try? await Task.sleep(nanoseconds: 400_000_000) // 0.4s
                if let idx = jobs.firstIndex(where: { $0.id == jobId }) {
                    jobs[idx].status = .running
                    jobs[idx].progress = Double(step) / 10.0
                    jobs[idx].updatedAt = Date()
                    saveJobs()
                }
            }

            if let idx = jobs.firstIndex(where: { $0.id == jobId }) {
                // اكتب فيديو MP4 صالح
                let url = await writeDummyVideo(jobId: jobId)
                jobs[idx].status = .done
                jobs[idx].progress = 1.0
                jobs[idx].outputURL = url.absoluteString
                jobs[idx].updatedAt = Date()
                saveJobs()
            }

            onComplete?(true)
        }
    }

    // MARK: - Persistence

    private func saveJobs() {
        do {
            let data = try JSONEncoder().encode(jobs)
            UserDefaults.standard.set(data, forKey: persistenceKey)
        } catch {
            print("⚠️ Failed to save jobs: \(error)")
        }
    }

    private func loadJobs() {
        guard let data = UserDefaults.standard.data(forKey: persistenceKey) else { return }
        do {
            jobs = try JSONDecoder().decode([RenderJob].self, from: data)
        } catch {
            print("⚠️ Failed to load jobs: \(error)")
        }
    }

    // MARK: - Dummy MP4 (صحيح)

    /// ينشئ فيديو MP4 صالح (صامت/أسود) كي تعمل المعاينة في AVPlayer
    private func writeDummyVideo(jobId: String) async -> URL {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("renders", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let url = dir.appendingPathComponent("\(jobId).mp4")

        // إعدادات الفيديو
        let width = 480
        let height = 640
        let fps: Int32 = 30
        let durationSeconds: Double = 1.5
        let frameCount = Int(Double(fps) * durationSeconds)

        do {
            // إن وُجد ملف سابق احذفه
            try? FileManager.default.removeItem(at: url)

            guard let writer = try? AVAssetWriter(outputURL: url, fileType: .mp4) else {
                throw NSError(domain: "MockJobsStore", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to create AVAssetWriter"])
            }

            let settings: [String: Any] = [
                AVVideoCodecKey: AVVideoCodecType.h264,
                AVVideoWidthKey: width,
                AVVideoHeightKey: height
            ]
            let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
            input.expectsMediaDataInRealTime = false

            let sourceAttrs: [String: Any] = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                kCVPixelBufferWidthKey as String: width,
                kCVPixelBufferHeightKey as String: height
            ]
            let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input,
                                                               sourcePixelBufferAttributes: sourceAttrs)

            guard writer.canAdd(input) else {
                throw NSError(domain: "MockJobsStore", code: -2, userInfo: [NSLocalizedDescriptionKey: "Cannot add writer input"])
            }
            writer.add(input)

            guard writer.startWriting() else {
                throw NSError(domain: "MockJobsStore", code: -3, userInfo: [NSLocalizedDescriptionKey: "Failed to start writing"])
            }
            writer.startSession(atSourceTime: .zero)

            // أنشئ PixelBuffer أسود
            var maybeBuffer: CVPixelBuffer?
            CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32BGRA, nil, &maybeBuffer)
            guard let pixelBuffer = maybeBuffer else {
                throw NSError(domain: "MockJobsStore", code: -4, userInfo: [NSLocalizedDescriptionKey: "Failed to create pixel buffer"])
            }
            CVPixelBufferLockBaseAddress(pixelBuffer, [])
            if let base = CVPixelBufferGetBaseAddress(pixelBuffer) {
                // BGRA = أسود بالكامل
                memset(base, 0, CVPixelBufferGetDataSize(pixelBuffer))
            }
            CVPixelBufferUnlockBaseAddress(pixelBuffer, [])

            let frameDuration = CMTime(value: 1, timescale: fps)
            var frameTime = CMTime.zero

            // اكتب عدة إطارات
            for _ in 0..<frameCount {
                while !input.isReadyForMoreMediaData { usleep(5_000) }
                adaptor.append(pixelBuffer, withPresentationTime: frameTime)
                frameTime = CMTimeAdd(frameTime, frameDuration)
            }

            input.markAsFinished()
            await writer.finishWriting()

            return url
        } catch {
            print("⚠️ Failed to write valid dummy mp4: \(error)")
            // رجّع مساراً (حتى لو فشل) كي لا نكسر المنطق
            return url
        }
    }
}
