//
//  KeyMomentStepView.swift
//  FrameFlow
//

import SwiftUI

/// Adım 1: Videoyu pozun oturduğu ana getir ve işaretle. Kırpma isteğe bağlı.
struct KeyMomentStepView: View {
    let viewModel: EntryEditorViewModel
    let player: PlayerController

    /// Kare düğmesine her basışta artar; titreşimi tetiklemek için (`sensoryFeedback`).
    @State private var frameStepCount = 0

    var body: some View {
        VStack(spacing: 16) {
            PlayerView(player: player.player)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .frame(maxHeight: .infinity)

            VStack(spacing: 2) {
                ScrubberBar(
                    currentTime: player.currentTime,
                    duration: player.duration,
                    trimStart: viewModel.trimStart,
                    trimEnd: viewModel.trimEnd,
                    keyMoment: viewModel.keyMoment
                ) { time in
                    player.pause()
                    player.seek(to: time)
                }

                HStack {
                    Text(player.currentTime.timecode)
                    Spacer()
                    Text(player.duration.timecode)
                }
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
            }

            playbackControls
            markButtons

            Text("Videoyu pozun tam oturduğu ana getir ve ★ Pozun anı'na dokun. Başlangıç ve bitiş isteğe bağlı.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            if viewModel.hasMarks {
                Button("İşaretleri temizle", role: .destructive) {
                    viewModel.clearMarks()
                }
                .font(.footnote)
            }
        }
        .padding()
        // Dokunsal geri bildirim: işaret koyunca ve kare kare ilerlerken hafif bir "tık".
        // `trigger` değeri her değiştiğinde iOS titreşimi çalar.
        .sensoryFeedback(.impact(weight: .medium), trigger: viewModel.keyMoment)
        .sensoryFeedback(.selection, trigger: viewModel.trimStart)
        .sensoryFeedback(.selection, trigger: viewModel.trimEnd)
        .sensoryFeedback(.selection, trigger: frameStepCount)
    }

    private var playbackControls: some View {
        HStack(spacing: 40) {
            Button {
                player.step(frames: -1)
                frameStepCount += 1
            } label: {
                Image(systemName: "backward.frame.fill")
            }
            .accessibilityLabel("Bir kare geri")

            Button {
                player.togglePlayPause()
            } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .font(.title)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel(player.isPlaying ? Text("Durdur") : Text("Oynat"))

            Button {
                player.step(frames: 1)
                frameStepCount += 1
            } label: {
                Image(systemName: "forward.frame.fill")
            }
            .accessibilityLabel("Bir kare ileri")
        }
        .font(.title2)
    }

    private var markButtons: some View {
        HStack(spacing: 12) {
            markButton("Başlangıç", systemImage: "arrow.right.to.line", value: viewModel.trimStart) {
                viewModel.markTrimStart()
            }

            Button {
                viewModel.markKeyMoment()
            } label: {
                // Simge metnin üstünde (yan düğmelerle aynı düzen): dar ekranda daha az genişlik ister.
                VStack(spacing: 2) {
                    Image(systemName: viewModel.keyMoment == nil ? "star" : "star.fill")
                    Text("Pozun anı")
                        .font(.headline)
                    Text(viewModel.keyMoment?.timecode ?? "—")
                        .font(.caption2.monospacedDigit())
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            // Yer daraldığında önce ana düğme yerini alsın; yan düğmeler sığmazsa küçülür.
            .layoutPriority(1)

            markButton("Bitiş", systemImage: "arrow.left.to.line", value: viewModel.trimEnd) {
                viewModel.markTrimEnd()
            }
        }
        // Dar ekranda ve büyük yazı boyutunda kelimeler ortadan bölünmesin
        // ("Başlangı-ç" gibi): her satır tek satır kalır, gerekirse yazı küçülür.
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }

    private func markButton(
        _ title: LocalizedStringKey,
        systemImage: String,
        value: Double?,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: systemImage)
                Text(title).font(.caption)
                Text(value?.timecode ?? "—")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.primary)
            }
            // Sabit genişlik yerine en az 72 nokta: büyük yazıda düğme biraz genişleyebilir.
            .frame(minWidth: 72)
        }
        .buttonStyle(.bordered)
    }
}
