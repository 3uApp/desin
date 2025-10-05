//
//  FieldLabel+AR.swift
//  Designer touch
//
//  Created by Badrshammry on 13/04/1447 AH.
//

//
//  FieldLabel+AR.swift
//  Designer touch
//

import Foundation

extension EditableField {
    /// اسم عربي لطيف للحقل (يفضَّل على label الإنجليزي القادم من المانيفست)
    var displayNameAr: String {
        switch key.lowercased() {
        case "subtitle", "sub_title": return "نص"
        case "title":                   return "العنوان"
        case "color1", "bg_color", "background", "background_color": return "لون الخلفية"
        case "color2", "accent", "accent_color":                      return "اللون المميِّز"
        case "logo", "image", "photo":                                return "الصورة / الشعار"
        default:
            // إن لم نعرف المفتاح نُسقِط إلى نوع الحقل بالعربية (EditableFieldType+AR.swift)
            return type.displayNameAr
        }
    }

    /// سطر مساعد عربي اختياري أسفل العنوان
    var helperAr: String {
        switch key.lowercased() {
        case "subtitle", "sub_title": return "اكتب النص الذي سيظهر في الفيديو"
        case "color1", "bg_color", "background", "background_color": return "اختر لون خلفية مناسب"
        case "color2", "accent", "accent_color": return "اختر لونًا مميِّزًا للتفاصيل"
        case "logo", "image", "photo": return "اختر صورة أو شعارًا بجودة جيدة"
        default: return "" // بدون سطر مساعد
        }
    }
}
