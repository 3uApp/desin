//
//  DBTemplate.swift
//  Designer touch
//
//  Created by Badrshammry on 13/04/1447 AH.
//


import Foundation

/// صف من جدول Supabase: templates
struct DBTemplate: Codable, Identifiable {
    let id: UUID
    let created_at: Date?
    let name: String
    let description: String?
    let duration: Int?
    let thumbnail_url: String?
    let preview_url: String?
    let project_url: String?
    
    /// الحقول القابلة للتخصيص كما هي في jsonb
    /// سنبقيها [String: Any]-like عبر Decodable مرن أو تُترك nil إذا فشل فكّها.
    let editable_fields: Data?

    enum CodingKeys: String, CodingKey {
        case id, created_at, name, description, duration
        case thumbnail_url, preview_url, project_url
        case editable_fields
    }
}
