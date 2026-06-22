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
            loadDuration(for: clip)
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
        Task.detached(priority: .userInitiated) { [weak self] in
            do {
                try await VideoProject.buildAndExport(clips: snapshot, to: outputURL) { p in
                    DispatchQueue.main.async { self?.exportProgress = p }
                }
                DispatchQueue.main.async {
                    self?.exportProgress = 1
                    self?.isExporting = false
                    self?.exportDone = true
                }
            } catch {
                DispatchQueue.main.async {
                    self?.exportError = error.localizedDescription
                    self?.isExporting = false
                }
            }
        }
    }

    // MARK: – Private

    private func loadDuration(for clip: VideoClip) {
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

    private static func buildAndExport(
        clips: [VideoClip],
        to outputURL: URL,
        onProgress: @escaping (Double) -> Void
    ) async throws {
        let composition = AVMutableComposition()
        guard
            let videoTrack = composition.addMutableTrack(
                withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
            let audioTrack = composition.addMutableTrack(
                withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)
        else { throw ExportError.compositionFailed }

        var cursor = CMTime.zero
        for clip in clips {
            let asset = AVURLAsset(url: clip.url)
            let duration = try await loadDuration(of: asset)
            let range = CMTimeRange(start: .zero, duration: duration)
            if let v = asset.tracks(withMediaType: .video).first {
                try videoTrack.insertTimeRange(range, of: v, at: cursor)
            }
            if let a = asset.tracks(withMediaType: .audio).first {
                try? audioTrack.insertTimeRange(range, of: a, at: cursor)
            }
            cursor = CMTimeAdd(cursor, duration)
        }

        try? FileManager.default.removeItem(at: outputURL)

        guard let session = AVAssetExportSession(
            asset: composition, presetName: AVAssetExportPresetHighestQuality
        ) else { throw ExportError.sessionFailed }
        session.outputURL = outputURL
        session.outputFileType = .mp4

        let pollTask = Task {
            while !Task.isCancelled {
                onProgress(Double(session.progress))
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }

        await withCheckedContinuation { cont in
            session.exportAsynchronously { cont.resume() }
        }
        pollTask.cancel()

        if session.status != .completed {
            throw session.error ?? ExportError.exportFailed
        }
    }

    private static func loadDuration(of asset: AVURLAsset) async throws -> CMTime {
        try await withCheckedThrowingContinuation { cont in
            asset.loadValuesAsynchronously(forKeys: ["duration", "tracks"]) {
                var err: NSError?
                if asset.statusOfValue(forKey: "duration", error: &err) == .loaded {
                    cont.resume(returning: asset.duration)
                } else {
                    cont.resume(throwing: err ?? ExportError.assetLoadFailed)
                }
            }
        }
    }

    enum ExportError: LocalizedError {
        case compositionFailed, sessionFailed, exportFailed, assetLoadFailed
        var errorDescription: String? {
            switch self {
            case .compositionFailed: return "Could not create video composition"
            case .sessionFailed:     return "Could not create export session"
            case .exportFailed:      return "Export failed"
            case .assetLoadFailed:   return "Could not load video asset"
            }
        }
    }
}
