//
//  Template.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

struct Template: Identifiable, Codable {
    let id: String
    let name: String
    let version: String
    let preview: Preview
    let editable: [EditableField]
    let aeBinding: AEBinding
    let createdAt: Date
    let updatedAt: Date
}

struct Preview: Codable {
    let thumbnail: String
    let video: String
    let durationSec: Int
}

struct AEBinding: Codable {
    let projectId: String
    let fields: [String: String]
}
