//
//  Purchase.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

struct Purchase: Identifiable, Codable {
    let id: String
    let userId: String
    let productId: String
    let storeReceiptHash: String
    let creditsAdded: Int
    let createdAt: Date
}
