//
//  PlayerController.swift
//  FrameFlow
//

import AVFoundation
import Observation

/// Tek bir videoyu oynatan, ileri/geri saran ve kare kare ilerleyen denetleyici.
///
/// `AVPlayer` kendi başına SwiftUI'a durum bildirmez. Bu sınıf onu sarmalar ve
/// `currentTime`, `isPlaying` gibi değerleri `@Observable` özellikler olarak sunar;
/// böylece arayüz bu değerler değiştikçe kendiliğinden güncellenir.
@Observable
final class PlayerController {
    let player: AVPlayer
    let duration: Double

    private(set) var currentTime: Double = 0
    private(set) var isPlaying = false

    // Arayüzü ilgilendirmeyen iç durum: gözlemlenmesine gerek yok.
    @ObservationIgnored private let seeker: PrecisionSeeker
    @ObservationIgnored private var timeObserver: Any?

    init(url: URL, duration: Double) {
        let player = AVPlayer(url: url)
        player.isMuted = true          // Hareket analizinde ses gerekmiyor.
        player.actionAtItemEnd = .pause
        self.player = player
        self.duration = duration
        self.seeker = PrecisionSeeker(player: player)

        // Saniyede 30 kez geçerli zamanı bildirir. Ayrıca oynatma başlayınca/durunca
        // ve zaman atlayınca (sarma, kare adımı) da çağrılır.
        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(value: 1, timescale: 30),
            queue: .main
        ) { [weak self] time in
            // Kapanış `.main` kuyruğunda çalışıyor; derleyiciye bunu garanti ediyoruz.
            MainActor.assumeIsolated {
                self?.handleTick(seconds: time.seconds)
            }
        }
    }

    private func handleTick(seconds: Double) {
        if !seeker.isSeeking, seconds.isFinite {
            currentTime = seconds
        }
        isPlaying = player.timeControlStatus != .paused
    }

    // MARK: - Oynatma

    func togglePlayPause() {
        isPlaying ? pause() : play()
    }

    func play() {
        if currentTime >= duration - 0.05 {
            seek(to: 0)
        }
        player.play()
        isPlaying = true
    }

    func pause() {
        player.pause()
        isPlaying = false
    }

    // MARK: - Sarma

    func seek(to seconds: Double) {
        let clamped = min(max(0, seconds), duration)
        currentTime = clamped
        seeker.seek(to: clamped)
    }

    /// Kare kare ilerle / geri git. Tek video için `step(byCount:)` tam kare hassasiyeti verir.
    func step(frames: Int) {
        pause()
        player.currentItem?.step(byCount: frames)
    }

    // MARK: - Temizlik

    /// Ekran kapanırken çağrılır: oynatmayı durdurur ve zaman gözlemcisini kaldırır.
    func teardown() {
        player.pause()
        if let timeObserver {
            player.removeTimeObserver(timeObserver)
            self.timeObserver = nil
        }
    }
}
