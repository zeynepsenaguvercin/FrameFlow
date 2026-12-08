//
//  ComparisonViewModel.swift
//  FrameFlow
//

import SwiftUI

/// Karşılaştırma ekranının durumu: hangi iki deneme, hangi mod, Ghost hizalaması.
@Observable
final class ComparisonViewModel {
    enum Mode: String, CaseIterable, Identifiable {
        case split
        case ghost

        var id: String { rawValue }

        var title: String {
            switch self {
            case .split: String(localized: "Bölünmüş")
            case .ghost: String(localized: "Hayalet")
            }
        }
    }

    /// Eskiden yeniye denemeler.
    let entries: [PracticeEntry]

    var entryA: PracticeEntry {
        didSet { if entryA != oldValue { rebuild() } }
    }
    var entryB: PracticeEntry {
        didSet { if entryB != oldValue { rebuild() } }
    }

    var mode: Mode = .split
    private(set) var manager: VideoComparisonManager?
    /// Yatay videolar alt alta, dikey videolar yan yana daha büyük görünür.
    private(set) var stacksVertically = false

    // MARK: Ghost hizalaması (B, A'nın üstünde)
    var overlayOpacity: Double = 0.5
    var overlayOffset: CGSize = .zero
    var overlayScale: CGFloat = 1
    var isMirrored = false

    @ObservationIgnored private let storage: VideoStorageService

    /// Varsayılan çift: ilk ve son deneme (en büyük gelişimi gösterir). `from` / `to`
    /// verilirse o çiftle açılır (örn. Ana Sayfa'daki "Bir ay önceki sen" kartı).
    /// En az iki deneme yoksa `nil` döner (failable init): karşılaştıracak bir şey yok.
    init?(skill: Skill, from: PracticeEntry? = nil, to: PracticeEntry? = nil,
          storage: VideoStorageService = .shared) {
        let sorted = skill.sortedEntries
        guard sorted.count >= 2, let first = sorted.first, let last = sorted.last else { return nil }
        self.storage = storage
        entries = sorted
        // Verilen deneme bu harekete ait değilse (silinmiş olabilir) varsayılana dön.
        entryA = from.flatMap { e in sorted.first { $0 == e } } ?? first
        entryB = to.flatMap { e in sorted.first { $0 == e } } ?? last
        rebuild()
    }

    var isAlignmentChanged: Bool {
        overlayOffset != .zero || overlayScale != 1 || isMirrored
    }

    func resetAlignment() {
        overlayOffset = .zero
        overlayScale = 1
        isMirrored = false
    }

    func teardown() {
        manager?.teardown()
    }

    // MARK: - Etiketler

    /// "30 Kas"; aynı gün birden çok deneme varsa saat de eklenir: "30 Kas 14:05".
    func shortLabel(for entry: PracticeEntry) -> String {
        let day = entry.date.formatted(.dateTime.day().month(.abbreviated))
        return hasSameDaySibling(entry) ? "\(day) \(entry.date.formatted(.dateTime.hour().minute()))" : day
    }

    func longLabel(for entry: PracticeEntry) -> String {
        let day = entry.date.formatted(.dateTime.day().month(.wide).year())
        return hasSameDaySibling(entry) ? "\(day), \(entry.date.formatted(.dateTime.hour().minute()))" : day
    }

    private func hasSameDaySibling(_ entry: PracticeEntry) -> Bool {
        entries.contains { $0 != entry && Calendar.current.isDate($0.date, inSameDayAs: entry.date) }
    }

    // MARK: - Kurulum

    private func rebuild() {
        manager?.teardown()
        manager = VideoComparisonManager(a: clip(for: entryA), b: clip(for: entryB))
        resetAlignment()

        let fileA = entryA.videoFileName
        let fileB = entryB.videoFileName
        Task {
            let ratioA = await storage.videoAspectRatio(forVideo: fileA) ?? 1
            let ratioB = await storage.videoAspectRatio(forVideo: fileB) ?? 1
            stacksVertically = ratioA > 1 && ratioB > 1
        }
    }

    private func clip(for entry: PracticeEntry) -> VideoComparisonManager.Clip {
        VideoComparisonManager.Clip(
            url: storage.videoURL(for: entry.videoFileName),
            keyMoment: entry.effectiveKeyMoment,
            start: entry.effectiveStart,
            end: entry.effectiveEnd
        )
    }
}
