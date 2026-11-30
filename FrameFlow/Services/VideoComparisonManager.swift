//
//  VideoComparisonManager.swift
//  FrameFlow
//

import AVFoundation
import Observation

/// İki videoyu aynı anda, pozun anına göre hizalı oynatan motor.
///
/// **Ortak zaman çizelgesi:** İki videonun kendi saatleri farklıdır (A'da poz 3.0 sn'de,
/// B'de 3.6 sn'de oturabilir). Bu sınıf tek bir ortak zaman (`time`) kullanır:
/// `time = 0` iki videonun da pozun anıdır. Her video için yerel zaman
/// `pozunAnı + time` olarak hesaplanır; böylece iki video hep aynı hareket evresini gösterir.
@Observable
final class VideoComparisonManager {
    /// Karşılaştırmaya giren bir videonun bilgileri (saniye).
    struct Clip {
        let url: URL
        let keyMoment: Double
        let start: Double
        let end: Double
    }

    static let rates: [Float] = [1, 0.5, 0.25]
    /// Kare adımı **zaman bazlı**: videolar farklı kare hızında (30 / 60 fps) olabilir.
    static let stepDuration = 1.0 / 30

    let playerA: AVPlayer
    let playerB: AVPlayer
    /// Ortak zamanın geçerli aralığı: iki videonun da kırpılan aralığında olan kısım.
    let range: ClosedRange<Double>

    private(set) var time: Double = 0
    private(set) var isPlaying = false
    private(set) var rate: Float = 1

    @ObservationIgnored private let clipA: Clip
    @ObservationIgnored private let clipB: Clip
    @ObservationIgnored private let seekerA: PrecisionSeeker
    @ObservationIgnored private let seekerB: PrecisionSeeker
    @ObservationIgnored private var timeObserver: Any?

    init(a: Clip, b: Clip) {
        clipA = a
        clipB = b
        playerA = Self.makePlayer(url: a.url)
        playerB = Self.makePlayer(url: b.url)
        seekerA = PrecisionSeeker(player: playerA)
        seekerB = PrecisionSeeker(player: playerB)

        // İki aralığın pozun anına göre kesişimi. Pozun anı her iki aralığın içinde
        // olduğundan 0 her zaman bu aralıktadır.
        let lower = max(a.start - a.keyMoment, b.start - b.keyMoment)
        let upper = min(a.end - a.keyMoment, b.end - b.keyMoment)
        range = lower <= upper ? lower...upper : 0...0

        // A "usta saat": zamanı ondan okuruz, B'yi ona göre denetleriz.
        timeObserver = playerA.addPeriodicTimeObserver(
            forInterval: CMTime(value: 1, timescale: 30),
            queue: .main
        ) { [weak self] time in
            MainActor.assumeIsolated {
                self?.handleTick(secondsA: time.seconds)
            }
        }

        // Açılışta iki videoyu da pozun anında durdurulmuş göster.
        seek(to: 0)
    }

    private static func makePlayer(url: URL) -> AVPlayer {
        let player = AVPlayer(url: url)
        player.isMuted = true
        player.actionAtItemEnd = .pause
        // `setRate(_:time:atHostTime:)` ile senkron başlatma için gerekli.
        player.automaticallyWaitsToMinimizeStalling = false
        return player
    }

    // MARK: - Oynatma

    func togglePlayPause() {
        isPlaying ? pause() : play()
    }

    func play() {
        var start = time
        if start >= range.upperBound - Self.stepDuration {
            start = range.lowerBound
        }
        startPlayback(at: start)
    }

    func pause() {
        isPlaying = false
        playerA.pause()
        playerB.pause()
    }

    /// İki oynatıcıyı aynı anda başlatır.
    ///
    /// Önce `play()`'i art arda çağırmak birkaç milisaniye kaymaya yol açar. Bunun yerine
    /// cihazın donanım saatinde (host clock) 0.1 sn sonrasını seçip iki oynatıcıya da
    /// "o an geldiğinde şu kareden, şu hızla başla" diyoruz. İkisi de aynı saate bağlı
    /// olduğu için birlikte başlarlar.
    private func startPlayback(at sharedTime: Double) {
        isPlaying = true
        time = sharedTime

        let localA = CMTime(seconds: clipA.keyMoment + sharedTime, preferredTimescale: 600)
        let localB = CMTime(seconds: clipB.keyMoment + sharedTime, preferredTimescale: 600)

        let isReady = playerA.currentItem?.status == .readyToPlay
            && playerB.currentItem?.status == .readyToPlay

        if isReady {
            let hostTime = CMTimeAdd(
                CMClockGetTime(CMClockGetHostTimeClock()),
                CMTime(seconds: 0.1, preferredTimescale: 600)
            )
            playerA.setRate(rate, time: localA, atHostTime: hostTime)
            playerB.setRate(rate, time: localB, atHostTime: hostTime)
        } else {
            // Videolar henüz hazır değilse basit yol: ikisini de sar ve başlat.
            playerA.seek(to: localA, toleranceBefore: .zero, toleranceAfter: .zero)
            playerB.seek(to: localB, toleranceBefore: .zero, toleranceAfter: .zero)
            playerA.rate = rate
            playerB.rate = rate
        }
    }

    /// Hızı sırayla değiştirir: 1x → 0.5x → 0.25x → 1x.
    func cycleRate() {
        let index = Self.rates.firstIndex(of: rate) ?? 0
        rate = Self.rates[(index + 1) % Self.rates.count]
        if isPlaying {
            startPlayback(at: time)
        }
    }

    // MARK: - Sarma

    /// Ortak zamanda bir ana gider; iki video da kendi karşılık gelen karesine sarılır.
    func seek(to sharedTime: Double) {
        let clamped = min(max(range.lowerBound, sharedTime), range.upperBound)
        time = clamped
        seekerA.seek(to: clipA.keyMoment + clamped)
        seekerB.seek(to: clipB.keyMoment + clamped)
    }

    func step(frames: Int) {
        pause()
        seek(to: time + Double(frames) * Self.stepDuration)
    }

    // MARK: - Senkron denetimi

    private func handleTick(secondsA: Double) {
        guard isPlaying, secondsA.isFinite, !seekerA.isSeeking, !seekerB.isSeeking else { return }

        let sharedTime = secondsA - clipA.keyMoment

        // Aralığın sonuna gelindi: başa dön (döngü).
        if sharedTime >= range.upperBound - Self.stepDuration / 2 {
            startPlayback(at: range.lowerBound)
            return
        }

        time = max(range.lowerBound, sharedTime)

        // B, A'dan iki kareden fazla saptıysa ikisini yeniden birlikte başlat.
        let bothPlaying = playerA.timeControlStatus == .playing && playerB.timeControlStatus == .playing
        let expectedB = clipB.keyMoment + sharedTime
        let drift = abs(playerB.currentTime().seconds - expectedB)
        if bothPlaying, drift > 2 * Self.stepDuration {
            startPlayback(at: sharedTime)
        }
    }

    // MARK: - Temizlik

    func teardown() {
        pause()
        if let timeObserver {
            playerA.removeTimeObserver(timeObserver)
            self.timeObserver = nil
        }
    }
}
