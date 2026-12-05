//
//  ComparisonControlsView.swift
//  FrameFlow
//

import SwiftUI

/// Ortak oynatma kontrolleri: zaman çubuğu, kare adımı, oynat/durdur, hız.
struct ComparisonControlsView: View {
    let manager: VideoComparisonManager

    @State private var frameStepCount = 0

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
                    frameStepCount += 1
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
                .accessibilityLabel(manager.isPlaying ? Text("Durdur") : Text("Oynat"))

                Button {
                    manager.step(frames: 1)
                    frameStepCount += 1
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
                        .background(Color(.tertiarySystemFill), in: Capsule())
                }
                .accessibilityLabel("Oynatma hızı \(rateText)")
            }
            .font(.title2)
        }
        .sensoryFeedback(.selection, trigger: frameStepCount)
        .sensoryFeedback(.selection, trigger: manager.rate)
    }

    /// Pozun anına göre konum: "−1.20 sn", "0.00 sn", "+0.43 sn".
    private var relativeTimeText: String {
        let time = manager.time
        let number: String
        if abs(time) < 0.005 {
            number = "0.00"
        } else {
            let sign = time > 0 ? "+" : "−"
            number = "\(sign)\(String(format: "%.2f", abs(time)))"
        }
        // "sn" birimi dile göre değişir (EN: "s").
        return String(localized: "\(number) sn")
    }

    private var rateText: String {
        switch manager.rate {
        case 1: "1x"
        case 0.5: "0.5x"
        default: "0.25x"
        }
    }
}
