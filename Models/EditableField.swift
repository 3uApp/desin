//
//  EditableField.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

enum EditableFieldType: String, Codable {
    case text, color, image, number, select, toggle
}

struct EditableField: Identifiable, Codable {
    var id: String { key }
    let key: String
    let label: String
    let type: EditableFieldType
    let defaultValue: String?
    let options: [String]?
    let constraints: [String: String]?
}
