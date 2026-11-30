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
    @ObservationIgnored private var timeObserver: Any?
    @ObservationIgnored private var isSeekInProgress = false
    @ObservationIgnored private var seekTarget: Double = 0

    init(url: URL, duration: Double) {
        self.player = AVPlayer(url: url)
        self.duration = duration
        player.isMuted = true          // Hareket analizinde ses gerekmiyor.
        player.actionAtItemEnd = .pause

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
        if !isSeekInProgress, seconds.isFinite {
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

    /// Kare-hassas sarma. Parmak hızlı sürüklenirken her konum için yeni bir `seek`
    /// başlatmak oynatıcıyı boğar; bu yüzden bir sarma bitmeden yenisini başlatmayız,
    /// sadece en son hedefi hatırlarız ("chase" yöntemi).
    func seek(to seconds: Double) {
        let clamped = min(max(0, seconds), duration)
        currentTime = clamped
        seekTarget = clamped
        if !isSeekInProgress {
            performSeek()
        }
    }

    private func performSeek() {
        isSeekInProgress = true
        let target = seekTarget
        Task { [weak self] in
            guard let self else { return }
            // `.zero` tolerans: en yakın anahtar kareye değil, tam istenen kareye git.
            _ = await self.player.seek(
                to: CMTime(seconds: target, preferredTimescale: 600),
                toleranceBefore: .zero,
                toleranceAfter: .zero
            )
            if target == self.seekTarget {
                self.isSeekInProgress = false
            } else {
                self.performSeek()   // Bu sırada yeni bir hedef geldi; ona git.
            }
        }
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
