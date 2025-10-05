//
//  EditableFieldType+AR.swift
//  Designer touch
//
//  Created by Badrshammry on 13/04/1447 AH.
//

import Foundation

/// ملاحظات مهمة:
/// - يجب أن يكون نوع الحقل المستخدم في كل المشروع هو `EditableFieldType`
///   (وليس `EditableField.FieldType`). تأكد أن جميع الملفات تعتمد هذا النوع.
///
/// - احتفظ بهذا الامتداد في هذا الملف فقط. لا تضف أي نسخة أخرى منه في
///   أي ملف View حتى لا يتكرر التعريف.

extension EditableFieldType {
    /// اسم العرض بالعربية لكل نوع من الحقول القابلة للتخصيص
    var displayNameAr: String {
        switch self {
        case .text:   return "نص"
        case .color:  return "لون"
        case .image:  return "صورة"
        case .number: return "رقم"
        case .select: return "اختيار"
        case .toggle: return "تبديل"
        }
    }
}
