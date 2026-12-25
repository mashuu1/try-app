import SwiftUI

/// One frame of the video for the videographer: preview, map and directions together.
struct VideoPage: View {
    let shot: Shot
    let number: Int
    let count: Int
    let shape: FrameShape
    let u: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Shot \(number) of \(count)").font(.system(size: 18, weight: .bold))
            if shape == .horizontal {
                SceneCanvas(shot: shot, u: u).frame(width: 336, height: 189)
                MapCanvas(shot: shot, shape: shape, u: u).frame(width: 336, height: 150)
            } else {
                HStack(spacing: 8) {
                    SceneCanvas(shot: shot, u: u).frame(width: 180, height: 320)
                    MapCanvas(shot: shot, shape: shape, u: u).frame(width: 148, height: 320)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                ForEach(shot.instructions(shape: shape), id: \.self) { Text("• " + $0) }
                if !shot.openQuestions.isEmpty {
                    Text("Check with the editor: " + shot.openQuestions.joined(separator: " "))
                        .foregroundStyle(Ink.camera).padding(.top, 3)
                }
            }
            .font(.system(size: 12))
            .minimumScaleFactor(0.7)
            Spacer(minLength: 0)
        }
        .padding(12)
        .foregroundStyle(Ink.person)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(red: 0.89, green: 0.91, blue: 0.93))
        .environment(\.colorScheme, .light)
    }
}
