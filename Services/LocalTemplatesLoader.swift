//
//  LocalTemplatesLoader.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

/// Loader يقرأ جميع ملفات Manifest (JSON) من داخل الـ Bundle ويحوّلها إلى [Template].
enum LocalTemplatesLoader {

    /// يستخدم أي Bundle يُمرَّر، الافتراضي هو Bundle.main
    static func loadAll(from bundle: Bundle = .main) throws -> [Template] {
        // ابحث عن جميع ملفات .json في أي مجلد داخل البندل
        let urls = bundle.urls(forResourcesWithExtension: "json", subdirectory: nil) ?? []

        // رشّح فقط الملفات التي تبدو كملفات مانيفست قوالب (اختياري)
        let candidateURLs = urls.filter { url in
            let name = url.deletingPathExtension().lastPathComponent.lowercased()
            return name.contains("intro") || name.contains("logo") || name.contains("template") || name.contains("manifest")
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        var templates: [Template] = []
        for url in candidateURLs {
            let data = try Data(contentsOf: url)
            do {
                let tpl = try decoder.decode(Template.self, from: data)
                templates.append(tpl)
            } catch {
                // إذا فشل ملف واحد نتابع بالباقي لكن نطبع للتشخيص
                print("⚠️ Failed to decode template at \(url.lastPathComponent): \(error)")
            }
        }

        // ترتيب أبجدي مبدئي
        templates.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        return templates
    }
}
