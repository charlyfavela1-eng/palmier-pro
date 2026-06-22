import AppKit
import SwiftUI

struct ExportView: View {
    @EnvironmentObject var project: VideoProject
    @Binding var isPresented: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            titleBar
            Divider()
            infoSection
            if project.isExporting { progressSection }
            if let err = project.exportError { errorSection(err) }
            if project.exportDone && !project.isExporting { successSection }
            Divider()
            footer
        }
        .frame(width: 360)
        .background(Theme.surface)
    }

    private var titleBar: some View {
        HStack {
            Text("Export")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.primary)
            Spacer()
        }
        .padding(Theme.Sp.xl)
    }

    private var infoSection: some View {
        VStack(spacing: 0) {
            infoRow("Clips", "\(project.clips.count)")
            Divider()
            infoRow("Format", "MP4 · H.264")
            Divider()
            infoRow("Quality", "Highest")
        }
        .padding(.vertical, Theme.Sp.sm)
    }

    @ViewBuilder
    private var progressSection: some View {
        VStack(alignment: .leading, spacing: Theme.Sp.xs) {
            HStack {
                Text("Exporting…")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.secondary)
                Spacer()
                Text("\(Int(project.exportProgress * 100))%")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.accent)
            }
            ProgressBar(value: project.exportProgress)
        }
        .padding(.horizontal, Theme.Sp.xl)
        .padding(.vertical, Theme.Sp.md)
    }

    private func errorSection(_ message: String) -> some View {
        HStack(spacing: Theme.Sp.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            Text(message)
                .font(.system(size: 11))
                .foregroundColor(.red)
        }
        .padding(.horizontal, Theme.Sp.xl)
        .padding(.bottom, Theme.Sp.md)
    }

    @ViewBuilder
    private var successSection: some View {
        HStack(spacing: Theme.Sp.sm) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
            Text("Export complete")
                .font(.system(size: 11))
                .foregroundColor(Theme.secondary)
        }
        .padding(.horizontal, Theme.Sp.xl)
        .padding(.bottom, Theme.Sp.md)
    }

    private var footer: some View {
        HStack {
            Button("Cancel") { isPresented = false }
                .buttonStyle(.plain)
                .foregroundColor(Theme.secondary)
            Spacer()
            Button(action: pickAndExport) {
                Text("Export…")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, Theme.Sp.md)
                    .padding(.vertical, Theme.Sp.xs)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.R.sm)
                            .fill(project.isExporting || project.clips.isEmpty
                                  ? Theme.accent.opacity(0.4) : Theme.accent)
                    )
            }
            .buttonStyle(.plain)
            .disabled(project.isExporting || project.clips.isEmpty)
        }
        .padding(Theme.Sp.xl)
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(Theme.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Theme.primary)
        }
        .padding(.horizontal, Theme.Sp.xl)
        .padding(.vertical, Theme.Sp.sm)
    }

    private func pickAndExport() {
        let panel = NSSavePanel()
        panel.allowedFileTypes = ["mp4"]
        panel.nameFieldStringValue = "export.mp4"
        panel.title = "Export Video"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        project.export(to: url)
    }
}

// Custom progress bar — ProgressView requires macOS 11+.
private struct ProgressBar: View {
    let value: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2).fill(Color.white.opacity(0.1))
                RoundedRectangle(cornerRadius: 2)
                    .fill(Theme.accent)
                    .frame(width: geo.size.width * CGFloat(max(0, min(1, value))))
            }
        }
        .frame(height: 4)
    }
}
