import AVFoundation
import AppKit
import SwiftUI

struct PlayerView: View {
    @EnvironmentObject var project: VideoProject
    @State private var isPlaying = false
    @State private var progress: Double = 0
    @State private var duration: Double = 1

    var body: some View {
        VStack(spacing: 0) {
            VideoLayer(player: project.player)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: Theme.Sp.xs) {
                scrubber
                controls
            }
            .padding(.horizontal, Theme.Sp.md)
            .padding(.vertical, Theme.Sp.sm)
            .background(Color.black.opacity(0.75))
        }
        .onReceive(
            Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()
        ) { _ in
            guard let item = project.player.currentItem else { return }
            let d = CMTimeGetSeconds(item.duration)
            let c = CMTimeGetSeconds(project.player.currentTime())
            if d.isFinite && d > 0 { duration = d; progress = c / d }
        }
    }

    private var scrubber: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.15)).frame(height: 3)
                Capsule()
                    .fill(Theme.accent)
                    .frame(width: geo.size.width * CGFloat(max(0, min(1, progress))), height: 3)
            }
            .frame(height: 3)
            .contentShape(Rectangle().size(CGSize(width: geo.size.width, height: 20)))
            .gesture(
                DragGesture(minimumDistance: 0).onChanged { val in
                    let ratio = max(0, min(1, val.location.x / geo.size.width))
                    progress = ratio
                    let target = CMTime(seconds: ratio * duration, preferredTimescale: 600)
                    project.player.seek(to: target,
                                        toleranceBefore: .zero,
                                        toleranceAfter: .zero)
                }
            )
        }
        .frame(height: 12)
    }

    private var controls: some View {
        HStack(spacing: Theme.Sp.lg) {
            Button(action: {
                project.player.seek(to: .zero)
                isPlaying = false
                project.player.pause()
                progress = 0
            }) {
                Image(systemName: "backward.end.fill")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.secondary)
            }
            .buttonStyle(.plain)

            Button(action: {
                if isPlaying { project.player.pause() } else { project.player.play() }
                isPlaying.toggle()
            }) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Theme.primary)
                    .frame(width: 28, height: 28)
            }
            .buttonStyle(.plain)

            Spacer()

            Text(timeLabel)
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(Theme.muted)
        }
    }

    private var timeLabel: String {
        let cur = max(0, Int(progress * duration))
        let tot = max(0, Int(duration))
        return String(format: "%d:%02d / %d:%02d", cur / 60, cur % 60, tot / 60, tot % 60)
    }
}

// MARK: – AVPlayerLayer via NSViewRepresentable

private struct VideoLayer: NSViewRepresentable {
    let player: AVPlayer

    func makeNSView(context: Context) -> PlayerHostView { PlayerHostView(player: player) }
    func updateNSView(_ nsView: PlayerHostView, context: Context) { nsView.player = player }
}

class PlayerHostView: NSView {
    private let playerLayer = AVPlayerLayer()

    var player: AVPlayer? {
        get { playerLayer.player }
        set { playerLayer.player = newValue }
    }

    init(player: AVPlayer) {
        super.init(frame: .zero)
        wantsLayer = true
        playerLayer.player = player
        playerLayer.videoGravity = .resizeAspect
        playerLayer.backgroundColor = NSColor.black.cgColor
        layer?.addSublayer(playerLayer)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        playerLayer.frame = bounds
    }
}
