//
//  Discipline.swift
//  FrameFlow
//

import Foundation
import SwiftData

/// Bir branş (örn. "Yoga", "Buz pateni"). Hareketler bir branşa aittir.
///
/// Branş ayrı bir model, çünkü hiç hareketi olmadan da var olabilmeli
/// (kullanıcı önce branşı açar, hareketleri sonra ekler).
@Model
final class Discipline {
    var id: UUID = UUID()
    var name: String = ""
    /// SF Symbols ikon adı (örn. "figure.yoga").
    var symbolName: String = DisciplinePreset.customSymbolName
    var createdAt: Date = Date.now

    /// Branş silinince hareketleri, hareketler silinince de denemeleri silinir (zincirleme cascade).
    @Relationship(deleteRule: .cascade, inverse: \Skill.discipline)
    var skills: [Skill] = []

    init(name: String, symbolName: String, createdAt: Date = .now) {
        self.id = UUID()
        self.name = name
        self.symbolName = symbolName
        self.createdAt = createdAt
    }

    /// Hareketler eklenme sırasına göre.
    var sortedSkills: [Skill] {
        skills.sorted { $0.createdAt < $1.createdAt }
    }

    /// Branştaki en son denemenin tarihi.
    var lastPracticeDate: Date? {
        skills.compactMap(\.lastPracticeDate).max()
    }

    /// Branş silinirken diskten temizlenecek tüm dosyalar.
    var storedFiles: [StoredVideoFiles] {
        skills.flatMap(\.storedFiles)
    }
}
