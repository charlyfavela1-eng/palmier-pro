import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var project = VideoProject()
    @State private var showImporter = false
    @State private var showExport = false

    var body: some View {
        HSplitView {
            MediaPanelView(project: project, showImporter: $showImporter)
                .frame(minWidth: 180, idealWidth: 220, maxWidth: 280)

            VStack(spacing: 0) {
                PlayerView(player: project.player)
                    .background(Color.black)

                Divider()
                    .background(Theme.border)

                TimelineView(project: project)
                    .frame(height: 148)
                    .background(Theme.background)
            }
        }
        .background(Theme.background)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showExport = true
                } label: {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
                .disabled(project.clips.isEmpty)
                .help("Export timeline as MP4")
            }
            ToolbarItem {
                Button {
                    showImporter = true
                } label: {
                    Label("Import", systemImage: "plus")
                }
                .help("Import video files")
            }
        }
        .fileImporter(
            isPresented: $showImporter,
            allowedContentTypes: [.movie, .mpeg4Movie, .quickTimeMovie, .video],
            allowsMultipleSelection: true
        ) { result in
            if let urls = try? result.get() {
                project.add(urls: urls)
            }
        }
        .sheet(isPresented: $showExport) {
            ExportView(project: project, isPresented: $showExport)
        }
    }
}
