import SwiftUI

/// The still parts of the video for the videographer: the words and the directions. The moving preview and the map are drawn into it (VideoMaker).
struct VideoPage: View {
    let shot: Shot
    let number: Int
    let count: Int
    let shape: FrameShape
    let from: String
    let steps: [String]
    let left: String

    static let size = CGSize(width: 360, height: 640)

    /// Where the preview and the map go.
    static func film(_ shape: FrameShape) -> CGRect {
        shape == .horizontal ? CGRect(x: 12, y: 44, width: 336, height: 189) : CGRect(x: 12, y: 44, width: 180, height: 320)
    }
    static func map(_ shape: FrameShape) -> CGRect {
        CGRect(x: 12, y: shape == .horizontal ? 241 : 372, width: 336, height: 184.8)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color(white: 0.955)
            HStack(alignment: .firstTextBaseline) {
                Text("Shot \(number) of \(count)").font(letters(20, 850, 100))
                Spacer()
                Text(from.isEmpty ? shot.seconds.seconds : "From \(from)").font(letters(13, 500, 50)).lineLimit(1)
            }
            .place(CGRect(x: 12, y: 8, width: 336, height: 32))
            words.place(space)
            if shape == .vertical { said.place(CGRect(x: 12, y: 564, width: 336, height: 68)) }
        }
        .foregroundStyle(Color(white: 0.086))
        .frame(width: VideoPage.size.width, height: VideoPage.size.height)
        .environment(\.colorScheme, .light)
        .environment(\.dynamicTypeSize, .large)
    }

    private var space: CGRect {
        shape == .horizontal ? CGRect(x: 14, y: 434, width: 332, height: 198) : CGRect(x: 202, y: 44, width: 146, height: 320)
    }

    private var said: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(shot.text.capital).font(Font(Allo.oblique(14) as CTFont)).lineLimit(3)
            if !left.isEmpty { Text(left).font(Font(Allo.oblique(11) as CTFont)).lineLimit(2) }
        }
        .minimumScaleFactor(0.7)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 5) {
            if shape == .horizontal { said.padding(.bottom, 3) }
            ForEach(Array(steps.enumerated()), id: \.offset) { _, step in
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Circle().frame(width: 4, height: 4).offset(y: -2)
                    Text(step).font(letters(12.5, 450, 0))
                }
            }
        }
        .minimumScaleFactor(0.6)
    }

    private func letters(_ size: CGFloat, _ weight: CGFloat, _ round: CGFloat) -> Font {
        Font(Allo.font(size, weight: weight, round: round) as CTFont)
    }
}

private extension View {
    func place(_ area: CGRect) -> some View {
        frame(width: area.width, height: area.height, alignment: .topLeading).offset(x: area.minX, y: area.minY)
    }
}
