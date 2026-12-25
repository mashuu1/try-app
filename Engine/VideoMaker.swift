import AVFoundation
import SwiftUI

/// Renders every shot into one video that plays on any phone.
@MainActor
enum VideoMaker {
    enum Problem: Error { case failed }
    static let size = CGSize(width: 360, height: 640)
    static let scale = 2.0

    static func make(_ project: Project, framesPerSecond: Int = 24, progress: (Double) -> Void) async throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let cleaned = project.name.components(separatedBy: CharacterSet(charactersIn: "/\\:?%*|\"<>\n")).joined(separator: " ")
        let name = cleaned.trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        let url = folder.appending(path: (name.isEmpty ? "Shots" : name) + ".mp4")
        let width = Int(size.width * scale), height = Int(size.height * scale)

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
                for i in 0..<counts[index] {
                    try Task.checkCancellation()
                    while !input.isReadyForMoreMediaData {
                        guard writer.status == .writing else { throw writer.error ?? Problem.failed }
                        try await Task.sleep(nanoseconds: 5_000_000)
                    }
                    let u = min(1, Double(i) / fps / shot.seconds)
                    let page = VideoPage(shot: shot, number: index + 1, count: project.shots.count, shape: project.shape, u: u)
                    try autoreleasepool {
                        let buffer = try draw(page, pool: adaptor.pixelBufferPool, width: width, height: height)
                        guard adaptor.append(buffer, withPresentationTime: CMTime(value: Int64(frame), timescale: Int32(framesPerSecond))) else {
                            throw writer.error ?? Problem.failed
                        }
                    }
                    frame += 1
                    if frame % 6 == 0 { progress(Double(frame) / Double(total)); await Task.yield() }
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

    private static func draw(_ page: VideoPage, pool: CVPixelBufferPool?, width: Int, height: Int) throws -> CVPixelBuffer {
        let renderer = ImageRenderer(content: page.frame(width: size.width, height: size.height))
        renderer.scale = scale
        renderer.isOpaque = true
        guard let pool, let image = renderer.cgImage else { throw Problem.failed }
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
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return buffer
    }
}
