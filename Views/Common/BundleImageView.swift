//
//  BundleImageView.swift
//  Designer touch
//
//  Created by Badrshammry on 13/04/1447 AH.
//

import SwiftUI

struct BundleImageView: View {
    let name: String
    let height: CGFloat?

    init(_ name: String, height: CGFloat? = nil) {
        self.name = name
        self.height = height
    }

    var body: some View {
        Group {
            if let ui = Self.loadImage(named: name) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color.secondary.opacity(0.08)
                    Image(systemName: "photo")
                        .font(.system(size: 28, weight: .regular))
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(height: height)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 2)
    }

    // MARK: - Loader
    private static func loadImage(named: String) -> UIImage? {
        // جرّب كما هو (قد ينجح إن كانت بالAssets)
        if let img = UIImage(named: named) { return img }

        let ns = named as NSString
        let base = ns.deletingPathExtension
        let ext  = ns.pathExtension.isEmpty ? "png" : ns.pathExtension

        if let url = Bundle.main.url(forResource: base, withExtension: ext) {
            return UIImage(contentsOfFile: url.path)
        }
        // محاولة أخيرة بلا امتداد (قد تكون jpeg)
        if let url = Bundle.main.url(forResource: base, withExtension: "jpg") {
            return UIImage(contentsOfFile: url.path)
        }
        if let url = Bundle.main.url(forResource: base, withExtension: "jpeg") {
            return UIImage(contentsOfFile: url.path)
        }
        return nil
    }
}
