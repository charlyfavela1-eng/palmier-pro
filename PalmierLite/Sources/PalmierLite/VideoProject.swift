import AVFoundation
import AppKit
import SwiftUI

struct VideoClip: Identifiable, Equatable {
    let id = UUID()
    let url: URL
    let name: String
    var duration: Double = 0

    static func == (lhs: VideoClip, rhs: VideoClip) -> Bool { lhs.id == rhs.id }

    var durationLabel: String {
        let t = max(0, Int(duration))
        return String(format: "%d:%02d", t / 60, t % 60)
    }
}

class VideoProject: ObservableObject {
    @Published var clips: [VideoClip] = []
    @Published var selectedID: UUID? = nil
    @Published var isExporting = false
    @Published var exportProgress: Double = 0
    @Published var exportError: String? = nil
    @Published var exportDone = false

    let player = AVPlayer()

    var selectedClip: VideoClip? { clips.first { $0.id == selectedID } }

    func add(urls: [URL]) {
        for url in urls {
            let clip = VideoClip(url: url, name: url.deletingPathExtension().lastPathComponent)
            clips.append(clip)
            fetchDuration(for: clip)
            if selectedID == nil { select(clip) }
        }
    }

    func select(_ clip: VideoClip) {
        selectedID = clip.id
        player.replaceCurrentItem(with: AVPlayerItem(url: clip.url))
        player.pause()
    }

    func remove(_ clip: VideoClip) {
        clips.removeAll { $0.id == clip.id }
        if selectedID == clip.id {
            if let first = clips.first { select(first) }
            else { selectedID = nil; player.replaceCurrentItem(with: nil) }
        }
    }

    func move(from source: IndexSet, to destination: Int) {
        clips.move(fromOffsets: source, toOffset: destination)
    }

    func export(to outputURL: URL) {
        guard !clips.isEmpty else { return }
        isExporting = true
        exportProgress = 0
        exportError = nil
        exportDone = false

        let snapshot = clips
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.runExport(clips: snapshot, to: outputURL)
        }
    }

    // MARK: – Private

    private func fetchDuration(for clip: VideoClip) {
        let asset = AVURLAsset(url: clip.url)
        asset.loadValuesAsynchronously(forKeys: ["duration"]) { [weak self] in
            guard asset.statusOfValue(forKey: "duration", error: nil) == .loaded else { return }
            let seconds = CMTimeGetSeconds(asset.duration)
            DispatchQueue.main.async {
                if let idx = self?.clips.firstIndex(where: { $0.id == clip.id }) {
                    self?.clips[idx].duration = seconds
                }
            }
        }
    }

    private func runExport(clips: [VideoClip], to outputURL: URL) {
        let composition = AVMutableComposition()
        guard
            let vTrack = composition.addMutableTrack(
                withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
            let aTrack = composition.addMutableTrack(
                withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)
        else { return fail("Could not create composition") }

        var cursor = CMTime.zero
        for clip in clips {
            let asset = AVURLAsset(url: clip.url)
            let sem = DispatchSemaphore(value: 0)
            asset.loadValuesAsynchronously(forKeys: ["duration", "tracks"]) {
                defer { sem.signal() }
                guard asset.statusOfValue(forKey: "duration", error: nil) == .loaded else { return }
                let duration = asset.duration
                let range = CMTimeRange(start: .zero, duration: duration)
                if let v = asset.tracks(withMediaType: .video).first {
                    try? vTrack.insertTimeRange(range, of: v, at: cursor)
                }
                if let a = asset.tracks(withMediaType: .audio).first {
                    try? aTrack.insertTimeRange(range, of: a, at: cursor)
                }
                cursor = CMTimeAdd(cursor, duration)
            }
            sem.wait()
        }

        try? FileManager.default.removeItem(at: outputURL)

        guard let session = AVAssetExportSession(
            asset: composition, presetName: AVAssetExportPresetHighestQuality
        ) else { return fail("Could not create export session") }

        session.outputURL = outputURL
        session.outputFileType = .mp4

        let exportSem = DispatchSemaphore(value: 0)
        session.exportAsynchronously { exportSem.signal() }

        while exportSem.wait(timeout: .now() + .milliseconds(100)) == .timedOut {
            let p = Double(session.progress)
            DispatchQueue.main.async { [weak self] in self?.exportProgress = p }
        }

        DispatchQueue.main.async { [weak self] in
            if session.status == .completed {
                self?.exportProgress = 1
                self?.exportDone = true
            } else {
                self?.exportError = session.error?.localizedDescription ?? "Export failed"
            }
            self?.isExporting = false
        }
    }

    private func fail(_ message: String) {
        DispatchQueue.main.async { [weak self] in
            self?.exportError = message
            self?.isExporting = false
        }
    }
}
