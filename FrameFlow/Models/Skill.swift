//
//  Skill.swift
//  FrameFlow
//

import Foundation
import SwiftData

/// Kullanıcının çalıştığı bir hareket (örn. "Aşağı Bakan Köpek").
@Model
final class Skill {
    var id: UUID = UUID()
    /// Kullanıcının verdiği ad. Hazır bir harekette boş bırakılır: o zaman ad,
    /// katalogdan o anki dilde gelir (`displayName`). Kullanıcı adı değiştirince dolar.
    var name: String = ""
    /// Hazır hareketin kalıcı anahtarı (örn. "yoga.downwardDog"). Kendi hareketinde `nil`.
    var presetKey: String?
    /// Kalıcı olarak saklanan ham değer. Kod içinde `status` kullanılır.
    var statusRaw: String = SkillStatus.learning.rawValue
    /// `name` ile aynı mantık: boşsa hazır hareketin ipucu gösterilir.
    var targetNote: String = ""
    var createdAt: Date = Date.now

    /// Hareketin ait olduğu branş. Ters ilişki: `Discipline.skills`.
    var discipline: Discipline?

    /// Bir hareket silindiğinde bağlı tüm denemeler de veritabanından silinir (`.cascade`).
    /// Not: Bu sadece veritabanı kayıtlarını siler; diskteki video dosyalarını
    /// `VideoStorageService` ile ayrıca silmemiz gerekir.
    @Relationship(deleteRule: .cascade, inverse: \PracticeEntry.skill)
    var entries: [PracticeEntry] = []

    init(
        name: String,
        presetKey: String? = nil,
        status: SkillStatus = .learning,
        targetNote: String = "",
        createdAt: Date = .now
    ) {
        self.id = UUID()
        self.name = name
        self.presetKey = presetKey
        self.statusRaw = status.rawValue
        self.targetNote = targetNote
        self.createdAt = createdAt
    }

    /// Hazır hareket tanımı (kullanıcının kendi hareketinde `nil`).
    var preset: PresetMove? { PresetCatalog.move(forKey: presetKey) }

    /// Ekranda gösterilecek ad: kullanıcı bir ad verdiyse o, yoksa katalogdan o anki dilde.
    var displayName: String {
        name.isEmpty ? (preset?.name.resolved ?? "") : name
    }

    /// Ekranda gösterilecek hedef notu (aynı mantık).
    var displayTargetNote: String {
        targetNote.isEmpty ? (preset?.note.resolved ?? "") : targetNote
    }

    /// Hesaplanan (computed) özellik: veritabanına yazılmaz, `statusRaw`'ı sarmalar.
    var status: SkillStatus {
        get { SkillStatus(rawValue: statusRaw) ?? .learning }
        set { statusRaw = newValue.rawValue }
    }

    /// Denemeler eskiden yeniye. İlişki dizisinin sırası garanti olmadığı için sıralıyoruz.
    var sortedEntries: [PracticeEntry] {
        entries.sorted { $0.date < $1.date }
    }

    var lastPracticeDate: Date? {
        entries.map(\.date).max()
    }

    /// Hareket silinirken diskten temizlenecek dosyalar.
    var storedFiles: [StoredVideoFiles] {
        entries.map(\.storedFiles)
    }
}
