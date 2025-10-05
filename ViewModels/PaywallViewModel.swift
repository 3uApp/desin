//
//  PaywallViewModel.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation
import StoreKit

@MainActor
final class PaywallViewModel: ObservableObject {
    @Published var products: [Product] = []
    @Published var isLoading = true
    @Published var errorMessage: String?

    let creditStore = CreditStore.shared

    // Fallback محلي عند غياب StoreKit
    struct LocalProduct: Identifiable {
        let id: String
        let displayName: String
        let displayPrice: String
        let creditsToAdd: Int
    }
    @Published var localProducts: [LocalProduct] = []

    init() {
        Task { await loadProducts() }
    }

    func loadProducts() async {
        isLoading = true
        errorMessage = nil
        do {
            let skProducts = try await Product.products(for: ["credits.5", "credits.20"])
            self.products = skProducts
            self.isLoading = false
        } catch {
            self.products = []
            self.localProducts = [
                .init(id: "credits.5",  displayName: "5 Credits",  displayPrice: "$0.99", creditsToAdd: 5),
                .init(id: "credits.20", displayName: "20 Credits", displayPrice: "$2.99", creditsToAdd: 20)
            ]
            self.errorMessage = "Using local products (StoreKit not configured)."
            self.isLoading = false
        }
    }

    func purchase(_ product: Product) async {
        do {
            let result = try await product.purchase()
            switch result {
            case .success(.verified):
                if product.id == "credits.5" { creditStore.add(5) }
                else if product.id == "credits.20" { creditStore.add(20) }
            default: break
            }
        } catch {
            errorMessage = "Purchase failed: \(error.localizedDescription)"
        }
    }

    func purchaseLocal(_ p: LocalProduct) {
        creditStore.add(p.creditsToAdd)
    }
}
