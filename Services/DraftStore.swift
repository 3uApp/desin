//
//  DraftStore.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

/// عنصر يمثل مسودة تخصيص لقالب معيّن
struct UserDraft: Codable {
    let templateId: String
    var params: [String: String]
    var updatedAt: Date
}

/// مخزن بسيط يعتمد UserDefaults لحفظ/استرجاع مسودات التخصيص
@MainActor
final class DraftStore {
    static let shared = DraftStore()
    private init() {}

    private func key(for templateId: String) -> String {
        "draft_\(templateId)"
    }

    /// استرجاع مسودة لقالب
    func load(templateId: String) -> [String: String]? {
        let k = key(for: templateId)
        guard let data = UserDefaults.standard.data(forKey: k) else { return nil }
        do {
            let draft = try JSONDecoder().decode(UserDraft.self, from: data)
            return draft.params
        } catch {
            print("⚠️ Draft decode failed for \(templateId): \(error)")
            return nil
        }
    }

    /// حفظ مسودة لقالب
    func save(templateId: String, params: [String: String]) {
        let draft = UserDraft(templateId: templateId, params: params, updatedAt: Date())
        do {
            let data = try JSONEncoder().encode(draft)
            UserDefaults.standard.set(data, forKey: key(for: templateId))
        } catch {
            print("⚠️ Draft encode failed for \(templateId): \(error)")
        }
    }

    /// حذف مسودة لقالب (اختياري)
    func clear(templateId: String) {
        UserDefaults.standard.removeObject(forKey: key(for: templateId))
    }
}
