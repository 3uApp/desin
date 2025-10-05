//
//  ThumbnailView.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import SwiftUI

struct ThumbnailView: View {
    let imageName: String

    var body: some View {
        Image(imageName)
            .resizable()
            .scaledToFill()
            .frame(maxWidth: .infinity, maxHeight: 180)
            .clipped()
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.secondary.opacity(0.1), lineWidth: 1)
            )
    }
}
