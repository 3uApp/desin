//
//  SupabaseClient.swift
//  Designer touch
//
//  Created by Badrshammry on 13/04/1447 AH.
//


import Foundation
import Supabase

enum SupabaseConfig {
    // ضع القيمتين من Supabase → Settings → API
    static let url = URL(string: "https://gmjgrsfpoahlgjuhejrw.supabase.co")!
    static let anonKey = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imdtamdyc2Zwb2FobGdqdWhlanJ3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTk1OTU1NzEsImV4cCI6MjA3NTE3MTU3MX0.QJp5EoRhkS2nM16dbV__9QR6lvFaTotvuA2tJBKFwJE" // SUPABASE_ANON_KEY
}

/// عميل وحيد للاستخدام في كل مكان.
enum SB {
    static let client: SupabaseClient = {
        let client = SupabaseClient(supabaseURL: SupabaseConfig.url,
                                    supabaseKey: SupabaseConfig.anonKey)
        return client
    }()
}
