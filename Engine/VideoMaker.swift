import AVFoundation
import SwiftUI

/// Draws every shot into one video that plays on any phone.
@MainActor
enum VideoMaker {
    enum Problem: Error { case failed }
    static let scale: CGFloat = 2

    static func make(_ project: Project, from name: String = "", framesPerSecond: Int = 24, progress: (Double) -> Void) async throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let cleaned = project.name.components(separatedBy: CharacterSet(charactersIn: "/\\:?%*|\"<>\n")).joined(separator: " ")
        let title = cleaned.trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        let url = folder.appending(path: (title.isEmpty ? "Shots" : title) + ".mp4")
        let width = Int(VideoPage.size.width * scale), height = Int(VideoPage.size.height * scale)

        let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: width, AVVideoHeightKey: height
        ])
        input.expectsMediaDataInRealTime = false
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32BGRA),
            kCVPixelBufferWidthKey as String: width, kCVPixelBufferHeightKey as String: height,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
        ])
        guard writer.canAdd(input) else { throw Problem.failed }
        writer.add(input)
        guard writer.startWriting() else { throw writer.error ?? Problem.failed }
        writer.startSession(atSourceTime: .zero)

        do {
            let fps = Double(framesPerSecond)
            // Each shot holds its last frame for one second, so there is time to read.
            let counts = project.shots.map { Int(($0.seconds + 1) * fps) }
            let total = max(1, counts.reduce(0, +))
            var frame = 0
            for (index, shot) in project.shots.enumerated() {
                let page = try await still(shot, number: index + 1, of: project, from: name)
                var film: CGImage?, map: CGImage?
                for i in 0..<counts[index] {
                    try Task.checkCancellation()
                    while !input.isReadyForMoreMediaData {
                        guard writer.status == .writing else { throw writer.error ?? Problem.failed }
                        try await Task.sleep(nanoseconds: 5_000_000)
                    }
                    let moment = Double(i) / fps / shot.seconds
                    // The held frames all look like the last one.
                    if moment <= 1 || film == nil {
                        film = await Brain.pen.picture(order(.moving, shot, project.shape, min(1, moment)))
                        map = await Brain.pen.picture(order(.map, shot, project.shape, min(1, moment)))
                    }
                    guard let film, let map else { throw Problem.failed }
                    let buffer = try draw(page, film, map, project.shape, pool: adaptor.pixelBufferPool, width: width, height: height)
                    guard adaptor.append(buffer, withPresentationTime: CMTime(value: Int64(frame), timescale: Int32(framesPerSecond))) else {
                        throw writer.error ?? Problem.failed
                    }
                    frame += 1
                    if frame % 6 == 0 { progress(Double(frame) / Double(total)) }
                }
            }
            input.markAsFinished()
            await writer.finishWriting()
            guard writer.status == .completed else { throw writer.error ?? Problem.failed }
            return url
        } catch {
            if writer.status == .writing { writer.cancelWriting() }
            try? FileManager.default.removeItem(at: folder)
            throw error
        }
    }

    private static func order(_ kind: Order.Kind, _ shot: Shot, _ shape: FrameShape, _ moment: Double) -> Order {
        let area = kind == .map ? VideoPage.map(shape) : VideoPage.film(shape)
        let height = kind == .map ? 220 : 620
        let width = kind == .map ? 400 : Int((620 * shape.ratio).rounded())
        return Order(kind: kind, plan: shot.plan, width: width, height: height, moment: moment, ratio: shape.ratio, detail: area.height * scale / CGFloat(height))
    }

    /// Everything on the page that doesn't move.
    static func still(_ shot: Shot, number: Int, of project: Project, from name: String) async throws -> CGImage {
        let ratio = project.shape.ratio
        let steps = await Brain.reader.ask([String].self, "how", [shot.plan, ratio]) ?? []
        let left = await Brain.reader.ask("leftShort", [shot.plan, ratio]) ?? ""
        let page = VideoPage(shot: shot, number: number, count: project.shots.count, shape: project.shape, from: name, steps: steps.map(ShotPage.together), left: left)
        let renderer = ImageRenderer(content: page)
        renderer.scale = scale
        renderer.isOpaque = true
        guard let image = renderer.cgImage else { throw Problem.failed }
        return image
    }

    private static func draw(_ page: CGImage, _ film: CGImage, _ map: CGImage, _ shape: FrameShape, pool: CVPixelBufferPool?, width: Int, height: Int) throws -> CVPixelBuffer {
        guard let pool else { throw Problem.failed }
        var made: CVPixelBuffer?
        CVPixelBufferPoolCreatePixelBuffer(nil, pool, &made)
        guard let buffer = made else { throw Problem.failed }
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        guard let context = CGContext(
            data: CVPixelBufferGetBaseAddress(buffer), width: width, height: height, bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(buffer), space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ) else { throw Problem.failed }
        context.draw(page, in: CGRect(x: 0, y: 0, width: width, height: height))
        // Core Graphics counts from the bottom.
        for (picture, area) in [(film, VideoPage.film(shape)), (map, VideoPage.map(shape))] {
            let place = CGRect(x: area.minX * scale, y: CGFloat(height) - area.maxY * scale, width: area.width * scale, height: area.height * scale)
            context.setFillColor(gray: 1, alpha: 1)
            context.fill(place)
            context.draw(picture, in: place)
        }
        return buffer
    }
}
