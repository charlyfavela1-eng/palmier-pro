import AppKit
import SwiftUI

struct ExportView: View {
    @ObservedObject var project: VideoProject
    @Binding var isPresented: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            titleBar
            Divider().background(Theme.border)
            info
            if project.isExporting { progressSection }
            if let err = project.exportError { errorSection(err) }
            if project.exportDone && !project.isExporting { successSection }
            Divider().background(Theme.border)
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

    private var info: some View {
        VStack(spacing: 0) {
            row("Clips", "\(project.clips.count)")
            Divider().background(Theme.border)
            row("Format", "MP4 · H.264")
            Divider().background(Theme.border)
            row("Quality", "Highest")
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
            ProgressView(value: project.exportProgress)
                .tint(Theme.accent)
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
                .keyboardShortcut(.cancelAction)
            Spacer()
            Button("Export…") { pickDestination() }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .disabled(project.isExporting || project.clips.isEmpty)
                .keyboardShortcut(.defaultAction)
        }
        .padding(Theme.Sp.xl)
    }

    private func row(_ label: String, _ value: String) -> some View {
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

    private func pickDestination() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.mpeg4Movie]
        panel.nameFieldStringValue = "export.mp4"
        panel.title = "Export Video"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        project.export(to: url)
    }
}
