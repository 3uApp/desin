//
//  CustomizeViewModel.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import SwiftUI
import Foundation
import UIKit

@MainActor
final class CustomizeViewModel: ObservableObject {
    let template: Template

    /// القيم المرسلة للرندر
    @Published var params: [String: String] = [:]

    /// صور محلية مختارة لكل مفتاح (اختياري للعرض)
    @Published var pickedImages: [String: UIImage] = [:]

    private let draftStore = DraftStore.shared

    init(template: Template) {
        self.template = template
        // 1) حمّل من المسودة إن وُجدت، وإلا من الـ defaults في المانيفست
        if let saved = draftStore.load(templateId: template.id) {
            self.params = saved
        } else {
            self.params = Self.makeInitialParams(from: template)
        }
    }

    /// يبني قيمًا ابتدائية من default في manifest
    private static func makeInitialParams(from template: Template) -> [String: String] {
        var dict: [String: String] = [:]
        for f in template.editable {
            if let def = f.defaultValue {
                dict[f.key] = def
            } else {
                switch f.type {
                case .text:   dict[f.key] = ""
                case .color:  dict[f.key] = "#FF0000"
                case .image:  dict[f.key] = ""
                case .number: dict[f.key] = "0"
                case .select: dict[f.key] = f.options?.first ?? ""
                case .toggle: dict[f.key] = "false"
                }
            }
        }
        return dict
    }

    // MARK: - Mutations (تحفظ تلقائيًا)

    func set(_ value: String, for key: String) {
        params[key] = value
        saveDraft()
    }

    func setImage(_ image: UIImage?, for key: String) {
        pickedImages[key] = image
        if let image = image, let path = saveImageTemp(image: image, nameHint: key) {
            params[key] = path
        } else {
            params[key] = ""
        }
        saveDraft()
    }

    // MARK: - Draft Persistence

    func saveDraft() {
        draftStore.save(templateId: template.id, params: params)
    }

    // MARK: - Utils

    /// يحفظ صورة مؤقتًا ويعيد المسار المحلي (للDebug فقط في M1/M2)
    private func saveImageTemp(image: UIImage, nameHint: String) -> String? {
        let name = "img_\(nameHint)_\(UUID().uuidString.prefix(8)).jpg"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        guard let data = image.jpegData(compressionQuality: 0.9) else { return nil }
        do {
            try data.write(to: url)
            return url.path
        } catch {
            print("Failed to write temp image: \(error)")
            return nil
        }
    }
}

// MARK: - Reset Defaults (مطلوبة لحلّ الأخطاء في CustomizeView)
extension CustomizeViewModel {
    func resetToDefaults() {
        for f in template.editable {
            if let def = f.defaultValue {
                set(def, for: f.key)
            } else {
                switch f.type {
                case .text, .image, .select:
                    set("", for: f.key)
                case .color:
                    set("#FF0000", for: f.key)
                case .number:
                    set("0", for: f.key)
                case .toggle:
                    set("false", for: f.key)
                }
            }
        }
    }
}

// MARK: - Render Job Creation (يفعّل التنقّل تلقائيًا إلى تبويب "الطلبات")
extension CustomizeViewModel {
    @discardableResult
    func createRenderJob() -> RenderJob {
        let job = MockJobsStore.shared.createJob(
            templateId: template.id,
            params: params
        )

        // اهتزاز خفيف للتأكيد
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        // إرسال الطلب لتبديل التبويب مع انيميشن لطيف
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation(.easeInOut(duration: 0.35)) {
                NotificationCenter.default.post(name: .SwitchToJobs, object: job.id)
            }
        }

        return job
    }
}
