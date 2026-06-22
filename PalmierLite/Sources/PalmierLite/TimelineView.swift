import SwiftUI

struct TimelineView: View {
    @EnvironmentObject var project: VideoProject

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            track
        }
    }

    private var header: some View {
        HStack {
            Text("Timeline")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(Theme.muted)
            Spacer()
            if !project.clips.isEmpty {
                Text(totalLabel)
                    .font(.system(size: 10))
                    .foregroundColor(Theme.muted)
            }
        }
        .padding(.horizontal, Theme.Sp.md)
        .padding(.vertical, Theme.Sp.xs)
    }

    private var track: some View {
        ScrollView(.horizontal, showsIndicators: true) {
            HStack(alignment: .top, spacing: 2) {
                if project.clips.isEmpty {
                    Text("Import clips to build your timeline")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.muted)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ForEach(project.clips) { clip in
                        ClipCell(clip: clip, isSelected: clip.id == project.selectedID)
                            .onTapGesture { project.select(clip) }
                    }
                }
            }
            .padding(Theme.Sp.sm)
            .frame(maxHeight: .infinity, alignment: .top)
        }
    }

    private var totalLabel: String {
        let t = max(0, Int(project.clips.reduce(0) { $0 + $1.duration }))
        return String(format: "Total %d:%02d", t / 60, t % 60)
    }
}

private struct ClipCell: View {
    let clip: VideoClip
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Sp.xxs) {
            Text(clip.name)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Theme.primary)
                .lineLimit(1)
            Spacer(minLength: 0)
            Text(clip.durationLabel)
                .font(.system(size: 9, design: .monospaced))
                .foregroundColor(Theme.muted.opacity(0.7))
        }
        .padding(.horizontal, Theme.Sp.sm)
        .padding(.vertical, Theme.Sp.xs)
        .frame(width: max(72, CGFloat(clip.duration) * 18), height: 72, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: Theme.R.sm)
                .fill(isSelected ? Theme.accent.opacity(0.25) : Theme.raised)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.R.sm)
                .strokeBorder(
                    isSelected ? Theme.accent : Color.white.opacity(0.06),
                    lineWidth: isSelected ? 1.5 : 0.5
                )
        )
    }
}
