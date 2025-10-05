//
//  CatalogViewModel.swift
//  Designer touch
//
//  Created by Badrsahmmry on 12/04/1447 AH.
//

import Foundation

@MainActor
final class CatalogViewModel: ObservableObject {
    @Published var templates: [Template] = []

    init() {
        Task { await loadTemplates() }
    }

    func loadTemplates() async {
        var found: [Template] = []
        let decoder = JSONDecoder()

        // 1) مسح شامل لكل ملفات .json داخل bundle (يدعم المجلدات الزرقاء/الصفراء)
        if let root = Bundle.main.resourceURL,
           let enumerator = FileManager.default.enumerator(
                at: root,
                includingPropertiesForKeys: nil,
                options: [.skipsHiddenFiles]
           ) {
            for case let url as URL in enumerator {
                guard url.pathExtension.lowercased() == "json" else { continue }
                do {
                    let data = try Data(contentsOf: url)
                    // نفكّ فقط ما يطابق نموذج Template ونتجاهل بقية JSON
                    if let t = try? decoder.decode(Template.self, from: data) {
                        found.append(t)
                    }
                } catch {
                    continue
                }
            }
        }

        // 2) إزالة التكرار حسب id + ترتيب أبجدي
        var seen = Set<String>()
        found = found.filter { t in
            guard !seen.contains(t.id) else { return false }
            seen.insert(t.id); return true
        }
        found.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

        // 3) Fallback لو ما لقينا مانيفست — قوالب تجريبية واضحة
        if found.isEmpty {
            found = fallbackTemplates()
        }

        await MainActor.run {
            self.templates = found
        }
    }

    // MARK: - Fallback (يُستخدم فقط إذا لم توجد أي ملفات مانيفست)
    private func fallbackTemplates() -> [Template] {
        let t1 = Template(
            id: "logo-reveal",
            name: "Logo Reveal",
            version: "1.0",
            preview: Preview(thumbnail: "placeholder", video: "", durationSec: 7),
            editable: [
                EditableField(key: "subtitle", label: "Subtitle", type: .text,
                              defaultValue: "Your tagline", options: nil, constraints: nil),
                EditableField(key: "color1", label: "Background Color", type: .color,
                              defaultValue: "#1E1E1E", options: nil, constraints: nil),
                EditableField(key: "color2", label: "Accent Color", type: .color,
                              defaultValue: "#5B7CFF", options: nil, constraints: nil),
                EditableField(key: "logo", label: "Logo", type: .image,
                              defaultValue: "", options: nil, constraints: nil)
            ],
            aeBinding: AEBinding(projectId: "AE_LOGOREVEAL_001", fields: [
                "subtitle": "EG_SUBTITLE",
                "color1":   "EG_COLOR1",
                "color2":   "EG_COLOR2",
                "logo":     "EG_LOGO"
            ]),
            createdAt: Date(),
            updatedAt: Date()
        )

        let t2 = Template(
            id: "simple-intro",
            name: "Simple Intro",
            version: "1.0",
            preview: Preview(thumbnail: "placeholder", video: "", durationSec: 5),
            editable: [
                EditableField(key: "title", label: "Title", type: .text,
                              defaultValue: "Hello", options: nil, constraints: nil),
                EditableField(key: "color1", label: "Main Color", type: .color,
                              defaultValue: "#FF0000", options: nil, constraints: nil)
            ],
            aeBinding: AEBinding(projectId: "AE_SIMPLE_001", fields: [
                "title":  "EG_TITLE",
                "color1": "EG_COLOR1"
            ]),
            createdAt: Date(),
            updatedAt: Date()
        )

        return [t1, t2]
    }
}
