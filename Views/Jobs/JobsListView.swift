//
//  JobsListView.swift
//  Designer touch
//
//  Created by Badrshammry on 12/04/1447 AH.
//

import SwiftUI

struct JobsListView: View {
    @EnvironmentObject var store: MockJobsStore
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if store.jobs.isEmpty {
                    EmptyStateView()
                        .padding(.horizontal, 24)
                } else {
                    List {
                        ForEach(store.jobs) { job in
                            NavigationLink(value: job.id) {
                                JobRow(job: job)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("الطلبات")
            .navigationDestination(for: String.self) { jobId in
                JobStatusView(jobId: jobId)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .SwitchToJobs)) { note in
            if let jobId = note.object as? String {
                path.append(jobId)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

private struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "film.stack")
                .font(.system(size: 44, weight: .regular))
                .foregroundStyle(.secondary)
            Text("لا توجد طلبات بعد")
                .font(.headline)
            Text("ابدأ من القوالب واختر «تخصيص»، ثم أنشئ طلب رندر لمشاهدة تقدّم المعالجة هنا.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 48)
    }
}

private struct JobRow: View {
    let job: RenderJob

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(job.templateIdDisplay)
                    .font(.headline)
                Spacer()
                StatusPill(status: job.status)
            }

            if let p = job.progress {
                ProgressView(value: p)
                    .tint(DTTheme.primary)
            }

            HStack(spacing: 12) {
                Label(job.createdAtFormatted, systemImage: "calendar")
                if let updated = job.updatedAtFormatted {
                    Label(updated, systemImage: "arrow.clockwise")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }
}

private struct StatusPill: View {
    let status: JobStatus

    var body: some View {
        Text(status.displayNameAr)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(status.backgroundColor)
            .foregroundStyle(status.foregroundColor)
            .clipShape(Capsule())
    }
}

private extension RenderJob {
    var templateIdDisplay: String {
        templateId.replacingOccurrences(of: "-", with: " ").capitalized
    }

    var createdAtFormatted: String {
        DateFormatter.arShort.string(from: createdAt)
    }

    var updatedAtFormatted: String? {
        DateFormatter.arShort.string(from: updatedAt)
    }
}

private extension JobStatus {
    var displayNameAr: String {
        switch self {
        case .queued:  return "بالانتظار"
        case .running: return "جاري المعالجة"
        case .done:    return "تم"
        case .failed:  return "فشل"
        }
    }

    var backgroundColor: Color {
        switch self {
        case .queued:  return Color(hex: "#94A3B8").opacity(0.18)
        case .running: return DTTheme.primary.opacity(0.18)
        case .done:    return DTTheme.success.opacity(0.18)
        case .failed:  return DTTheme.danger.opacity(0.18)
        }
    }

    var foregroundColor: Color {
        switch self {
        case .queued:  return Color(hex: "#94A3B8")
        case .running: return DTTheme.primary
        case .done:    return DTTheme.success
        case .failed:  return DTTheme.danger
        }
    }
}

private extension DateFormatter {
    static let arShort: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale(identifier: "ar")
        df.dateStyle = .medium
        df.timeStyle = .short
        return df
    }()
}
