//
//  PrecisionSeeker.swift
//  FrameFlow
//

import AVFoundation

/// Bir `AVPlayer`'ı kare-hassas ve tıkanmadan sarar.
///
/// `.zero` toleranslı `seek` en yakın anahtar kareye değil, tam istenen kareye gider;
/// doğru ama pahalıdır. Parmak zaman çubuğunda hızla kayarken her konum için yeni bir
/// `seek` başlatmak oynatıcıyı boğar. Bu yüzden bir sarma bitmeden yenisini başlatmayız,
/// sadece en son hedefi hatırlarız ("chase" yöntemi).
final class PrecisionSeeker {
    private let player: AVPlayer
    private var target: Double = 0
    private(set) var isSeeking = false

    init(player: AVPlayer) {
        self.player = player
    }

    func seek(to seconds: Double) {
        target = seconds
        if !isSeeking {
            performSeek()
        }
    }

    private func performSeek() {
        isSeeking = true
        let destination = target
        Task { [weak self] in
            guard let self else { return }
            _ = await self.player.seek(
                to: CMTime(seconds: destination, preferredTimescale: 600),
                toleranceBefore: .zero,
                toleranceAfter: .zero
            )
            if destination == self.target {
                self.isSeeking = false
            } else {
                self.performSeek()   // Bu sırada yeni bir hedef geldi; ona git.
            }
        }
    }
}
