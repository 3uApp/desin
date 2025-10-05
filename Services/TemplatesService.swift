//
//  TemplatesService.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation
import Supabase

/// بدّل هذا المفتاح إلى `true` عندما تفعّل Supabase فعليًا
private let USE_SUPABASE = false

@MainActor
final class TemplatesService {
    static let shared = TemplatesService()
    private init() {}

    /// جلب كل القوالب (سواء من Supabase أو بيانات محلية)
    func fetchAll() async throws -> [DBTemplate] {
        if USE_SUPABASE {
            return try await fetchAllFromSupabase()
        } else {
            return mockTemplates()
        }
    }

    // MARK: - Supabase
    private func fetchAllFromSupabase() async throws -> [DBTemplate] {
        let rows: [DBTemplate] = try await SB.client
            .database
            .from("templates")
            .select("*")
            .order("created_at", ascending: false)
            .execute()
            .value
        return rows
    }

    // MARK: - بيانات تجريبية (في حال Supabase مغلق)
    private func mockTemplates() -> [DBTemplate] {
        return [
            DBTemplate(
                id: UUID(),
                created_at: Date(),
                name: "Modern Intro",
                description: "قالب موشن سريع لمدة قصيرة",
                duration: 15,
                thumbnail_url: nil,
                preview_url: nil,
                project_url: "https://drive.google.com",
                editable_fields: nil
            )
        ]
    }
}
