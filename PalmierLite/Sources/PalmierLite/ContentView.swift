import AppKit
import SwiftUI

struct ContentView: View {
    @EnvironmentObject var project: VideoProject
    @State private var showExport = false

    var body: some View {
        VStack(spacing: 0) {
            toolbarBar
            Divider()
            HSplitView {
                MediaPanelView()
                    .frame(minWidth: 180, idealWidth: 220, maxWidth: 280)

                VStack(spacing: 0) {
                    PlayerView()
                        .background(Color.black)

                    Divider()

                    TimelineView()
                        .frame(height: 148)
                        .background(Theme.background)
                }
            }
        }
        .background(Theme.background)
        .sheet(isPresented: $showExport) {
            ExportView(isPresented: $showExport)
                .environmentObject(project)
        }
    }

    private var toolbarBar: some View {
        HStack(spacing: Theme.Sp.md) {
            Button(action: openFilePicker) {
                HStack(spacing: Theme.Sp.xs) {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .semibold))
                    Text("Import")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(Theme.primary)
                .padding(.horizontal, Theme.Sp.md)
                .padding(.vertical, Theme.Sp.xs)
                .background(
                    RoundedRectangle(cornerRadius: Theme.R.sm)
                        .fill(Theme.raised)
                )
            }
            .buttonStyle(.plain)

            Spacer()

            Text("Palmier Lite")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Theme.muted)

            Spacer()

            Button(action: { showExport = true }) {
                HStack(spacing: Theme.Sp.xs) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 11, weight: .semibold))
                    Text("Export")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(project.clips.isEmpty ? Theme.muted : Theme.primary)
                .padding(.horizontal, Theme.Sp.md)
                .padding(.vertical, Theme.Sp.xs)
                .background(
                    RoundedRectangle(cornerRadius: Theme.R.sm)
                        .fill(project.clips.isEmpty ? Theme.raised.opacity(0.5) : Theme.raised)
                )
            }
            .buttonStyle(.plain)
            .disabled(project.clips.isEmpty)
        }
        .padding(.horizontal, Theme.Sp.md)
        .padding(.vertical, Theme.Sp.sm)
        .background(Theme.surface)
    }

    private func openFilePicker() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedFileTypes = ["mov", "mp4", "m4v", "avi", "mkv", "mts", "m2ts"]
        panel.title = "Import Media"
        if panel.runModal() == .OK {
            project.add(urls: panel.urls)
        }
    }
}
