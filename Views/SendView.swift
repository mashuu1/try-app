import AVKit
import SwiftUI

/// Makes one video of the whole storyboard and opens the share menu.
struct SendView: View {
    let project: Project
    /// The person who made it. Empty if they gave no name.
    let from: String
    @Environment(\.dismiss) private var dismiss
    @State private var progress = 0.0
    @State private var video: URL?
    @State private var player: AVPlayer?
    @State private var failed = false
    @State private var attempt = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                if let video, let player {
                    VideoPlayer(player: player)
                        .aspectRatio(9.0 / 16, contentMode: .fit)
                        .framed()
                    ShareLink(item: video) {
                        Text("Send video")
                            .allo(17, 600)
                            .foregroundStyle(Look.onKey)
                            .frame(maxWidth: .infinity, minHeight: 54)
                            .background(Look.ink, in: Capsule())
                    }
                    Text("It plays on any phone. The videographer doesn’t need this app.").quiet()
                } else if failed {
                    EmptyPage(icon: "camera", title: "The video couldn’t be made", text: "Check that this iPhone has free storage, then try again.")
                    WideButton(text: "Try again") {
                        failed = false
                        attempt += 1
                    }
                } else {
                    Text("Making the video").allo(22, 750, round: 100)
                    ProgressView(value: progress).tint(Look.red).padding(.horizontal, 40)
                }
            }
            .foregroundStyle(Look.ink)
            .multilineTextAlignment(.center)
            .padding(20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Look.bg)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { Text("Send to videographer").allo(17, 650, round: 100).foregroundStyle(Look.ink) }
                ToolbarItem(placement: .topBarTrailing) { BarButton(icon: "close", label: "Close") { dismiss() } }
            }
        }
        .task(id: attempt) {
            guard video == nil else { return }
            progress = 0
            do {
                let url = try await VideoMaker.make(project, from: from) { progress = $0 }
                player = AVPlayer(url: url)
                video = url
            } catch is CancellationError {
                // Someone closed the page.
            } catch {
                failed = true
            }
        }
    }
}
