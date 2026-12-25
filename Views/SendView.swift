import AVKit
import SwiftUI

struct SendView: View {
    let project: Project
    @Environment(\.dismiss) private var dismiss
    @State private var progress = 0.0
    @State private var video: URL?
    @State private var player: AVPlayer?
    @State private var failed = false
    @State private var attempt = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                if let video, let player {
                    VideoPlayer(player: player)
                        .aspectRatio(9.0 / 16, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    ShareLink("Send video", item: video).buttonStyle(.borderedProminent).controlSize(.large)
                    Text("It plays on any phone. The videographer doesn’t need this app.").font(.subheadline).foregroundStyle(.secondary)
                } else if failed {
                    ContentUnavailableView {
                        Label("The video couldn’t be made", systemImage: "exclamationmark.triangle")
                    } description: {
                        Text("Check that this iPhone has free storage, then try again.")
                    } actions: {
                        Button("Try again") { failed = false; attempt += 1 }
                    }
                } else {
                    ProgressView(value: progress) { Text("Making the video") }.padding(.horizontal, 40)
                }
            }
            .multilineTextAlignment(.center)
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle("Send to videographer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
        .task(id: attempt) {
            guard video == nil else { return }
            progress = 0
            do {
                let url = try await VideoMaker.make(project) { progress = $0 }
                player = AVPlayer(url: url)
                video = url
            } catch is CancellationError {
            } catch {
                failed = true
            }
        }
    }
}
