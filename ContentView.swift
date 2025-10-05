//
//  ContentView.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import SwiftUI

// تعريف الإشعار في ملف واحد فقط لتفادي التعارض
extension Notification.Name {
    static let SwitchToJobs = Notification.Name("SwitchToJobs")
}

struct ContentView: View {
    @State private var selectedTab: Tab = .templates

    var body: some View {
        TabView(selection: $selectedTab) {
            CatalogView()
                .tabItem { Label("القوالب", systemImage: "square.grid.2x2") }
                .tag(Tab.templates)

            JobsListView()
                .tabItem { Label("الطلبات", systemImage: "list.bullet") }
                .tag(Tab.jobs)

            PaywallView()
                .tabItem { Label("الأرصدة", systemImage: "creditcard") }
                .tag(Tab.credits)
        }
        .tint(DTTheme.primary)
        .background(DTTheme.background.ignoresSafeArea())
        .environment(\.layoutDirection, .rightToLeft)
        .environmentObject(MockJobsStore.shared)
        .onReceive(NotificationCenter.default.publisher(for: .SwitchToJobs)) { _ in
            withAnimation(.easeInOut(duration: 0.35)) { selectedTab = .jobs }
        }
        .onAppear {
            UserDefaults.standard.set(["ar"], forKey: "AppleLanguages")
            UserDefaults.standard.synchronize()
          //  TemplatesService.shared.testConnection()
        }
        task {
            do {
                let rows = try await TemplatesService.shared.fetchAll()
                print("✅ Supabase templates count:", rows.count)
                if let first = rows.first {
                    print("🧪 First template:", first.name, first.thumbnail_url ?? "no thumbnail")
                }
            } catch {
                print("❌ Supabase fetch error:", error.localizedDescription)
            }
        }
    }

    enum Tab { case templates, jobs, credits }
}
