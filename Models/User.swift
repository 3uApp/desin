//
//  User.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

struct User: Identifiable, Codable {
    let id: String
    let email: String
    var credits: Int
    let createdAt: Date
    let updatedAt: Date
}
