//
//  JobStatusView.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import SwiftUI
import UIKit
import QuickLook
import AVKit

struct JobStatusView: View {
    @EnvironmentObject var store: MockJobsStore
    let jobId: String

    // حالات العرض
    @State private var showShare = false
    @State private var showCopiedAlert = false
    @State private var previewURL: URL?            // نستخدم sheet(item:) للـ Quick Look

    // الحصول على الطلب الحالي
    private var job: RenderJob? { store.jobs.first { $0.id == jobId } }

    // ألوان/نصوص الحالة
    private func statusColor(_ s: JobStatus) -> Color {
        switch s {
        case .queued:  return Color(hex: "#94A3B8")
        case .running: return DTTheme.primary
        case .done:    return DTTheme.success
        case .failed:  return DTTheme.danger
        }
    }
    private func statusText(_ s: JobStatus) -> String {
        switch s {
        case .queued:  return "بالانتظار"
        case .running: return "جاري المعالجة"
        case .done:    return "تم"
        case .failed:  return "فشل"
        }
    }

    var body: some View {
        Form {
            if let job {
                // التفاصيل
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("معرّف الطلب").font(.caption).foregroundColor(DTTheme.textSecondary)
                        Text(job.id).font(.system(size: 16, weight: .semibold))
                        Divider()
                        Text("القالب").font(.caption).foregroundColor(DTTheme.textSecondary)
                        Text(job.templateId)
                        Divider()
                        HStack {
                            Text("الحالة").font(.caption).foregroundColor(DTTheme.textSecondary)
                            Spacer()
                            Text(statusText(job.status))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(statusColor(job.status))
                        }
                        if let p = job.progress { ProgressView(value: p).tint(DTTheme.primary) }
                    }
                    .padding(.vertical, 4)
                } header: { Text("التفاصيل") }

                // النتيجة
                if let urlStr = job.outputURL {
                    let url = URL(string: urlStr) ?? URL(fileURLWithPath: urlStr)
                    Section {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("رابط الإخراج").font(.caption).foregroundColor(DTTheme.textSecondary)

                            Text(url.lastPathComponent.isEmpty ? url.absoluteString : url.lastPathComponent)
                                .font(.footnote)
                                .foregroundColor(DTTheme.primary)
                                .textSelection(.enabled)

                            HStack(spacing: 10) {
                                Button {
                                    showShare = true
                                } label: {
                                    Label("مشاركة", systemImage: "square.and.arrow.up")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(DTSecondaryButtonStyle())

                                Button {
                                    // فتح Quick Look بملء الشاشة مع الحفاظ على نسبة الأبعاد
                                    previewURL = url
                                } label: {
                                    Label("معاينة", systemImage: "play.rectangle")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(DTGhostButtonStyle())
                            }

                            Button {
                                UIPasteboard.general.string = url.absoluteString
                                UINotificationFeedbackGenerator().notificationOccurred(.success)
                                showCopiedAlert = true
                            } label: {
                                Label("نسخ الرابط", systemImage: "doc.on.doc")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(DTGhostButtonStyle())
                        }
                        .padding(.vertical, 4)
                    } header: { Text("النتيجة") }
                    .sheet(isPresented: $showShare) {
                        UIActivityViewControllerWrapper(items: [url])
                            .presentationDetents([.medium, .large])
                            .presentationDragIndicator(.visible)
                    }
                    .sheet(item: $previewURL) { item in
                        QLPreviewControllerWrapper(itemURL: item)
                            .ignoresSafeArea()
                            .presentationDetents([.large])      // يعرض المشغل كبيرًا
                            .presentationDragIndicator(.visible)
                    }
                }

                // المعلمات
                if !job.params.isEmpty {
                    Section("المعلمات المستخدمة") {
                        ForEach(job.params.sorted(by: { $0.key < $1.key }), id: \.key) { k, v in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(k).font(.caption).foregroundColor(DTTheme.textSecondary)
                                Text(v)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }

                // الخطأ
                if let err = job.errorMessage {
                    Section("خطأ") { Text(err).foregroundColor(DTTheme.danger) }
                }
            } else {
                Section { Text("لم يتم العثور على الطلب").foregroundColor(DTTheme.textSecondary) }
            }
        }
        .navigationTitle("حالة الطلب")
        .navigationBarTitleDisplayMode(.inline)
        .environment(\.layoutDirection, .rightToLeft)
        .backChevron()
        .alert("تم نسخ الرابط", isPresented: $showCopiedAlert) {
            Button("حسنًا", role: .cancel) {}
        } message: {
            Text("يمكنك الآن لصق الرابط ومشاركته.")
        }
    }
}
// جعل URL قابلاً للتعريف للاستخدام مع .sheet/.fullScreenCover
extension URL: Identifiable {
    public var id: String { absoluteString }
}

// مشغّل فيديو يحافظ على نسبة الأبعاد (Aspect Fit) بملء الشاشة
struct AVPlayerViewControllerWrapper: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let vc = AVPlayerViewController()
        let player = AVPlayer(url: url)
        vc.player = player
        vc.showsPlaybackControls = true
        vc.videoGravity = .resizeAspect   // يحافظ على نسبة الأبعاد (لا يمدّ الفيديو)
        // بدء التشغيل تلقائيًا بعد ظهور الشاشة حتى لا يُغلق فجأة
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            player.play()
        }
        return vc
    }

    func updateUIViewController(_ vc: AVPlayerViewController, context: Context) {}

    static func dismantleUIViewController(_ vc: AVPlayerViewController, coordinator: ()) {
        vc.player?.pause()
    }
}
private enum PresentedSheet: Identifiable {
    case share(URL)
    case preview(URL)

    var id: String {
        switch self {
        case .share(let url):   return "share:\(url.absoluteString)"
        case .preview(let url): return "preview:\(url.absoluteString)"
        }
    }
}
// MARK: - ShareSheet
struct UIActivityViewControllerWrapper: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}

// MARK: - Quick Look Preview
private struct QLPreviewControllerWrapper: UIViewControllerRepresentable {
    let itemURL: URL

    func makeUIViewController(context: Context) -> QLPreviewController {
        let ctrl = QLPreviewController()
        ctrl.dataSource = context.coordinator
        return ctrl
    }

    func updateUIViewController(_ uiViewController: QLPreviewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(itemURL: itemURL)
    }

    final class Coordinator: NSObject, QLPreviewControllerDataSource {
        let itemURL: URL
        init(itemURL: URL) { self.itemURL = itemURL }
        func numberOfPreviewItems(in controller: QLPreviewController) -> Int { 1 }
        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
            itemURL as NSURL
        }
    }
}
