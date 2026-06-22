import AppKit
import SwiftUI

struct MediaPanelView: View {
    @EnvironmentObject var project: VideoProject

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            if project.clips.isEmpty {
                emptyState
            } else {
                clipList
            }
        }
        .background(Theme.surface)
    }

    private var header: some View {
        HStack {
            Text("Media")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Theme.secondary)
            Spacer()
            Button(action: openFilePicker) {
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Theme.Sp.md)
        .padding(.vertical, Theme.Sp.sm)
    }

    private var emptyState: some View {
        VStack(spacing: Theme.Sp.md) {
            Image(systemName: "film")
                .font(.system(size: 28, weight: .light))
                .foregroundColor(Theme.muted)
            Text("No media")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.muted)
            Button(action: openFilePicker) {
                Text("Import Files")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, Theme.Sp.md)
                    .padding(.vertical, Theme.Sp.xs)
                    .background(RoundedRectangle(cornerRadius: Theme.R.sm).fill(Theme.accent))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Theme.Sp.xl)
    }

    private var clipList: some View {
        List {
            ForEach(project.clips) { clip in
                ClipRow(clip: clip, isSelected: clip.id == project.selectedID)
                    .contentShape(Rectangle())
                    .onTapGesture { project.select(clip) }
                    .contextMenu {
                        Button("Remove from Project") { project.remove(clip) }
                    }
            }
            .onMove { project.move(from: $0, to: $1) }
        }
        .listStyle(.sidebar)
        .background(Theme.surface)
    }

    private func openFilePicker() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowedFileTypes = ["mov", "mp4", "m4v", "avi", "mkv", "mts", "m2ts"]
        panel.title = "Import Media"
        if panel.runModal() == .OK { project.add(urls: panel.urls) }
    }
}

private struct ClipRow: View {
    let clip: VideoClip
    let isSelected: Bool

    var body: some View {
        HStack(spacing: Theme.Sp.sm) {
            RoundedRectangle(cornerRadius: Theme.R.xs)
                .fill(Theme.raised)
                .frame(width: 36, height: 24)
                .overlay(
                    Image(systemName: "film")
                        .font(.system(size: 10))
                        .foregroundColor(Theme.muted)
                )

            VStack(alignment: .leading, spacing: 1) {
                Text(clip.name)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.primary)
                    .lineLimit(1)
                Text(clip.durationLabel)
                    .font(.system(size: 9))
                    .foregroundColor(Theme.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, Theme.Sp.xxs)
        .background(isSelected ? Theme.accent.opacity(0.15) : Color.clear)
        .cornerRadius(Theme.R.xs)
    }
}
