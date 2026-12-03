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

    /// - Parameter entries: Tarihe göre **yeniden eskiye** sıralı denemeler.
    init(entries: [PracticeEntry], now: Date = .now, calendar: Calendar = .current) {
        let latest = entries.first { $0.skill != nil }
        lastSkill = latest?.skill
        lastPracticeDate = latest?.date

        let weekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
        let thisWeek = entries.filter { $0.date >= weekStart }
        weekEntryCount = thisWeek.count
        weekSkillCount = Set(thisWeek.compactMap { $0.skill?.id }).count

        progressSkill = entries.lazy
            .compactMap(\.skill)
            .first { $0.entries.count >= 2 }
    }
}

/// Ana sayfadan gidilebilecek sayfalar.
enum HomeRoute: Hashable {
    case skill(Skill)
    case compare(Skill)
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
