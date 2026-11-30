//
//  ComparisonControlsView.swift
//  FrameFlow
//

import SwiftUI

/// Ortak oynatma kontrolleri: zaman çubuğu, kare adımı, oynat/durdur, hız.
struct ComparisonControlsView: View {
    let manager: VideoComparisonManager

    private var lower: Double { manager.range.lowerBound }
    private var length: Double { manager.range.upperBound - manager.range.lowerBound }

    var body: some View {
        VStack(spacing: 8) {
            VStack(spacing: 2) {
                // Zaman çubuğu 0'dan başlar; ortak zamanı (pozun anı = 0) ona kaydırıyoruz.
                ScrubberBar(
                    currentTime: manager.time - lower,
                    duration: length,
                    keyMoment: -lower
                ) { position in
                    manager.pause()
                    manager.seek(to: position + lower)
                }

                HStack {
                    Text(relativeTimeText)
                        .monospacedDigit()
                    Spacer()
                    Label("Pozun anı", systemImage: "star.fill")
                        .labelStyle(.titleAndIcon)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            HStack(spacing: 36) {
                Button {
                    manager.step(frames: -1)
                } label: {
                    Image(systemName: "backward.frame.fill")
                }
                .accessibilityLabel("Bir kare geri")

                Button {
                    manager.togglePlayPause()
                } label: {
                    Image(systemName: manager.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(manager.isPlaying ? "Durdur" : "Oynat")

                Button {
                    manager.step(frames: 1)
                } label: {
                    Image(systemName: "forward.frame.fill")
                }
                .accessibilityLabel("Bir kare ileri")

                Button {
                    manager.cycleRate()
                } label: {
                    Text(rateText)
                        .font(.subheadline.monospacedDigit().weight(.semibold))
                        .frame(minWidth: 52)
                        .padding(.vertical, 6)
                        .background(.quaternary.opacity(0.6), in: Capsule())
                }
                .accessibilityLabel("Oynatma hızı \(rateText)")
            }
            .font(.title2)
        }
    }

    /// Pozun anına göre konum: "−1.20 sn", "Pozun anı", "+0.43 sn".
    private var relativeTimeText: String {
        let time = manager.time
        if abs(time) < 0.005 { return "Pozun anı" }
        let sign = time > 0 ? "+" : "−"
        return "\(sign)\(String(format: "%.2f", abs(time))) sn"
    }

    private var rateText: String {
        switch manager.rate {
        case 1: "1x"
        case 0.5: "0.5x"
        default: "0.25x"
        }
    }
}
