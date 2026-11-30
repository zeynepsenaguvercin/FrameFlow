// Usage: swift make_test_video.swift <output.mov> <variant 0|1>
// Generates a 6s vertical 720x1280 30fps H.264 video of a simple stick figure
// raising its arms, with a frame counter. Variant 1 is shifted and slightly slower.
import AVFoundation
import AppKit
import CoreText

let args = CommandLine.arguments
let outURL = URL(fileURLWithPath: args[1])
let variant = Int(args[2]) ?? 0
try? FileManager.default.removeItem(at: outURL)

let width = 720, height = 1280, fps: Int32 = 30, seconds = 6
let writer = try AVAssetWriter(outputURL: outURL, fileType: .mov)
let input = AVAssetWriterInput(mediaType: .video, outputSettings: [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: width,
    AVVideoHeightKey: height,
])
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
    kCVPixelBufferWidthKey as String: width,
    kCVPixelBufferHeightKey as String: height,
])
writer.add(input)
writer.startWriting()
writer.startSession(atSourceTime: .zero)

let total = Int(fps) * seconds
for frame in 0..<total {
    while !input.isReadyForMoreMediaData { Thread.sleep(forTimeInterval: 0.005) }
    var pb: CVPixelBuffer?
    CVPixelBufferPoolCreatePixelBuffer(nil, adaptor.pixelBufferPool!, &pb)
    let buffer = pb!
    CVPixelBufferLockBaseAddress(buffer, [])
    let ctx = CGContext(data: CVPixelBufferGetBaseAddress(buffer), width: width, height: height,
                        bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)!

    // Background
    let bg = variant == 0 ? CGColor(red: 0.93, green: 0.95, blue: 0.98, alpha: 1) : CGColor(red: 0.98, green: 0.95, blue: 0.92, alpha: 1)
    ctx.setFillColor(bg); ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
    // Floor
    ctx.setFillColor(CGColor(gray: 0.75, alpha: 1)); ctx.fill(CGRect(x: 0, y: 0, width: width, height: 220))

    // Pose progress: rises to full pose at 50% (variant 0) or 60% (variant 1), holds, then relaxes.
    let t = Double(frame) / Double(total)
    let peak = variant == 0 ? 0.5 : 0.6
    let p = t < peak ? t / peak : max(0, 1 - (t - 0.85) / 0.15)
    let progress = min(1, p)

    let cx = Double(width) / 2 + (variant == 0 ? 0 : 40)
    let hipY = 520.0
    let shoulderY = 820.0
    let color = variant == 0 ? CGColor(red: 0.15, green: 0.35, blue: 0.8, alpha: 1) : CGColor(red: 0.85, green: 0.35, blue: 0.15, alpha: 1)
    ctx.setStrokeColor(color); ctx.setFillColor(color); ctx.setLineWidth(22); ctx.setLineCap(.round)

    // Legs (widen with progress), body, head
    let legSpread = 60 + 140 * progress
    ctx.move(to: CGPoint(x: cx, y: hipY)); ctx.addLine(to: CGPoint(x: cx - legSpread, y: 230))
    ctx.move(to: CGPoint(x: cx, y: hipY)); ctx.addLine(to: CGPoint(x: cx + legSpread, y: 230))
    ctx.move(to: CGPoint(x: cx, y: hipY)); ctx.addLine(to: CGPoint(x: cx, y: shoulderY))
    ctx.strokePath()
    ctx.fillEllipse(in: CGRect(x: cx - 55, y: shoulderY + 30, width: 110, height: 110))

    // Arms: from hanging down (-80°) to horizontal (0°)
    let angle = (-80 + 80 * progress) * Double.pi / 180
    let armLen = 230.0
    for side in [-1.0, 1.0] {
        ctx.move(to: CGPoint(x: cx, y: shoulderY))
        ctx.addLine(to: CGPoint(x: cx + side * armLen * cos(angle), y: shoulderY + armLen * sin(angle)))
    }
    ctx.strokePath()

    // Frame counter text
    let label = String(format: "%@  %02d:%02d", variant == 0 ? "DENEME A" : "DENEME B", frame / Int(fps), frame % Int(fps))
    let attr = NSAttributedString(string: label, attributes: [
        .font: NSFont.monospacedDigitSystemFont(ofSize: 44, weight: .bold),
        .foregroundColor: NSColor.black,
    ])
    let line = CTLineCreateWithAttributedString(attr)
    ctx.textPosition = CGPoint(x: 40, y: Double(height) - 90)
    CTLineDraw(line, ctx)

    CVPixelBufferUnlockBaseAddress(buffer, [])
    adaptor.append(buffer, withPresentationTime: CMTime(value: CMTimeValue(frame), timescale: fps))
}

input.markAsFinished()
let done = DispatchSemaphore(value: 0)
writer.finishWriting { done.signal() }
done.wait()
print(writer.status == .completed ? "OK \(outURL.path)" : "FAILED \(String(describing: writer.error))")
