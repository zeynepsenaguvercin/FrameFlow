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
    var name: String = ""
    /// Kalıcı olarak saklanan ham değer. Kod içinde `status` kullanılır.
    var statusRaw: String = SkillStatus.learning.rawValue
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
        status: SkillStatus = .learning,
        targetNote: String = "",
        createdAt: Date = .now
    ) {
        self.id = UUID()
        self.name = name
        self.statusRaw = status.rawValue
        self.targetNote = targetNote
        self.createdAt = createdAt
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
