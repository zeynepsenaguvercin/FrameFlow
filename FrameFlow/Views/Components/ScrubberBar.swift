//
//  ScrubberBar.swift
//  FrameFlow
//

import SwiftUI

/// Zaman çubuğu: parmakla sürükleyerek sarma, kırpılan aralığı ve pozun anını gösterir.
struct ScrubberBar: View {
    let currentTime: Double
    let duration: Double
    var trimStart: Double?
    var trimEnd: Double?
    var keyMoment: Double?
    let onScrub: (Double) -> Void

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let start = xPosition(for: trimStart ?? 0, width: width)
            let end = xPosition(for: trimEnd ?? duration, width: width)

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.quaternary)
                    .frame(height: 6)

                // Kırpılan (oynatılacak) aralık.
                Capsule()
                    .fill(Color.accentColor.opacity(0.4))
                    .frame(width: max(0, end - start), height: 6)
                    .offset(x: start)

                // Pozun anı.
                if let keyMoment {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                        .offset(x: xPosition(for: keyMoment, width: width) - 6, y: -16)
                }

                // Oynatma başlığı.
                Circle()
                    .fill(.white)
                    .overlay(Circle().stroke(.black.opacity(0.15)))
                    .shadow(color: .black.opacity(0.2), radius: 2, y: 1)
                    .frame(width: 20, height: 20)
                    .offset(x: xPosition(for: currentTime, width: width) - 10)
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard width > 0 else { return }
                        let fraction = min(max(0, value.location.x / width), 1)
                        onScrub(Double(fraction) * duration)
                    }
            )
        }
        .frame(height: 44)
        .accessibilityElement()
        .accessibilityLabel("Zaman çubuğu")
        .accessibilityValue(currentTime.timecode)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onScrub(min(duration, currentTime + 0.5))
            case .decrement: onScrub(max(0, currentTime - 0.5))
            @unknown default: break
            }
        }
    }

    private func xPosition(for time: Double, width: CGFloat) -> CGFloat {
        guard duration > 0 else { return 0 }
        return CGFloat(min(max(0, time / duration), 1)) * width
    }
}
