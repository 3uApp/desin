//
//  CreditStore.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

@MainActor
final class CreditStore: ObservableObject {
    static let shared = CreditStore()
    private let key = "credit_store_credits"

    @Published private(set) var credits: Int = 0

    private init() {
        credits = UserDefaults.standard.integer(forKey: key)
    }

    private func persist() {
        UserDefaults.standard.set(credits, forKey: key)
    }

    /// إضافة رصيد
    func add(_ amount: Int) {
        guard amount > 0 else { return }
        credits += amount
        persist()
    }

    /// حجز (خصم فوري) لعدد كريدت – يعيد true إذا نجح
    @discardableResult
    func reserve(_ amount: Int) -> Bool {
        guard amount > 0, credits >= amount else { return false }
        credits -= amount
        persist()
        return true
    }

    /// إرجاع رصيد (مثلاً لو فشل الرندر)
    func refund(_ amount: Int) {
        guard amount > 0 else { return }
        credits += amount
        persist()
    }
}
