//
//  TemplateDetailViewModel.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import Foundation

@MainActor
final class TemplateDetailViewModel: ObservableObject {
    let template: Template
    init(template: Template) {
        self.template = template
    }
}
