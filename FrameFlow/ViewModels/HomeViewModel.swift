//
//  HomeViewModel.swift
//  FrameFlow
//

import Foundation
import PhotosUI
import SwiftUI

/// Ana sayfada gösterilecek özet. Tamamen mevcut denemelerden hesaplanır;
/// ayrıca bir şey saklamıyoruz.
struct HomeSummary {
    /// En son çalışılan hareket.
    let lastSkill: Skill?
    let lastPracticeDate: Date?
    let weekEntryCount: Int
    let weekSkillCount: Int
    /// En son çalışılan ve en az iki denemesi olan hareket (karşılaştırılabilir).
    let progressSkill: Skill?

    /// Haftanın ilk günü (takvime göre: Türkiye'de Pazartesi, ABD'de Pazar).
    let weekStart: Date
    /// Bu hafta pratik yapılan günler: haftanın başından kaçıncı gün (0...6).
    let weekPracticeDays: Set<Int>
    /// Bugün haftanın kaçıncı günü (0...6).
    let todayIndex: Int

    /// "Bir ay önceki sen": yaklaşık bir ay önceki deneme ile en yenisi.
    let pastMoment: ProgressMoment?

    /// - Parameter entries: Tarihe göre **yeniden eskiye** sıralı denemeler.
    init(entries: [PracticeEntry], now: Date = .now, calendar: Calendar = .current) {
        let latest = entries.first { $0.skill != nil }
        lastSkill = latest?.skill
        lastPracticeDate = latest?.date

        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        let thisWeek = entries.filter { $0.date >= weekStart }
        weekEntryCount = thisWeek.count
        weekSkillCount = Set(thisWeek.compactMap { $0.skill?.id }).count

        // Hedef "gün" sayar, deneme değil: aynı gün üç deneme eklemek bir gündür.
        func dayIndex(_ date: Date) -> Int {
            calendar.dateComponents([.day], from: weekStart, to: calendar.startOfDay(for: date)).day ?? 0
        }
        self.weekStart = weekStart
        weekPracticeDays = Set(thisWeek.map { dayIndex($0.date) })
        todayIndex = dayIndex(now)

        progressSkill = entries.lazy
            .compactMap(\.skill)
            .first { $0.entries.count >= 2 }

        pastMoment = ProgressMoment.find(in: entries, now: now, calendar: calendar)
    }

    var weekDayCount: Int { weekPracticeDays.count }
}

/// Bir hareketin geçmişteki bir denemesi ile en yeni denemesi: "o zaman ve şimdi".
struct ProgressMoment {
    let skill: Skill
    let then: PracticeEntry
    let latest: PracticeEntry

    /// İki deneme arasında kaç gün var.
    let dayGap: Int
    /// Aradaki (iki uç dahil) deneme sayısı.
    let entryCount: Int

    /// Geriye bakılan en kısa süre: bundan yakın denemeler "gelişim" göstermeye yetmez.
    static let minimumDays = 28
    /// Hareket bu kadar gündür çalışılmıyorsa "şimdi" eskimiş demektir; kart çıkmaz.
    static let recentDays = 14

    /// En son çalışılan hareketlerden başlayarak, yakın zamanda çalışılmış ve en az
    /// bir ay önce de denemesi olan ilkini bulur. "O zaman" denemesi, bir ay öncesine
    /// en yakın (bir aydan eski en yeni) denemedir.
    /// - Parameter entries: Yeniden eskiye sıralı denemeler.
    static func find(in entries: [PracticeEntry], now: Date, calendar: Calendar) -> ProgressMoment? {
        guard let cutoff = calendar.date(byAdding: .day, value: -minimumDays, to: now),
              let recent = calendar.date(byAdding: .day, value: -recentDays, to: now) else { return nil }

        var seen = Set<UUID>()
        for entry in entries {
            // Liste yeniden eskiye: buradan sonrası artık "yakın zamanda" değil.
            guard entry.date >= recent else { break }
            guard let skill = entry.skill, seen.insert(skill.id).inserted else { continue }

            let sorted = skill.sortedEntries
            guard let then = sorted.last(where: { $0.date <= cutoff }) else { continue }
            let gap = calendar.dateComponents([.day], from: then.date, to: entry.date).day ?? 0
            let count = sorted.filter { $0.date >= then.date && $0.date <= entry.date }.count
            return ProgressMoment(skill: skill, then: then, latest: entry, dayGap: gap, entryCount: count)
        }
        return nil
    }
}

/// Haftalık hedef: haftada kaç gün pratik. Tek bir sayı olduğu için veritabanında değil
/// `@AppStorage` (yani `UserDefaults`) içinde saklanır.
enum WeeklyGoal {
    static let storageKey = "weeklyGoalDays"
    /// Akıllı varsayılan: dinlenme günlerine yer bırakan, ulaşılabilir bir hedef.
    static let defaultDays = 3
    static let range = 1...7
}

/// Ana sayfadan gidilebilecek sayfalar.
enum HomeRoute: Hashable {
    case skill(Skill)
    case compare(Skill)
    /// Belirli iki denemeyle açılan karşılaştırma.
    case comparePair(Skill, from: PracticeEntry, to: PracticeEntry)
}

/// Ana sayfanın ekran durumu: hızlı "Yeni deneme" akışı.
@Observable
final class HomeViewModel {
    var pickerItem: PhotosPickerItem?
    var editorRequest: EntryEditorRequest?

    func handlePickedItem(for skill: Skill?) {
        guard let pickerItem, let skill else { return }
        editorRequest = .new(skill: skill, item: pickerItem)
        self.pickerItem = nil
    }

    /// Saate göre selamlama.
    func greeting(at date: Date = .now, calendar: Calendar = .current) -> String {
        switch calendar.component(.hour, from: date) {
        case 5..<12: String(localized: "Günaydın")
        case 12..<18: String(localized: "İyi günler")
        case 18..<23: String(localized: "İyi akşamlar")
        default: String(localized: "İyi geceler")
        }
    }
}
