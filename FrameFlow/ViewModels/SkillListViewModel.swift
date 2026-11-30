//
//  SkillListViewModel.swift
//  FrameFlow
//

import Foundation
import SwiftData

/// Hareket formunun hangi amaçla açıldığı. `.sheet(item:)` için `Identifiable`.
enum SkillFormMode: Identifiable {
    /// Verilen branşa yeni hareket.
    case new(Discipline)
    case edit(Skill)

    var id: String {
        switch self {
        case .new(let discipline): "new-\(discipline.id.uuidString)"
        case .edit(let skill): "edit-\(skill.id.uuidString)"
        }
    }
}

/// Bir branşın hareket listesinin mantığı ve ekran durumu.
@Observable
final class SkillListViewModel {
    /// Açık olan form (yeni / düzenle). `nil` ise form kapalı.
    var formMode: SkillFormMode?
    /// Silme onayı bekleyen hareket.
    var skillPendingDeletion: Skill?

    var isConfirmingDeletion: Bool {
        get { skillPendingDeletion != nil }
        set { if !newValue { skillPendingDeletion = nil } }
    }

    private let storage: VideoStorageService

    init(storage: VideoStorageService = .shared) {
        self.storage = storage
    }

    // MARK: - Hazır paket

    /// Branşın adına uyan hazır paket (örn. "Yoga" → 8 poz).
    func starterPack(for discipline: Discipline) -> StarterPack? {
        DisciplinePreset.matching(name: discipline.name)?.starterPack
    }

    /// Paketteki hareketleri branşa ekler; aynı isimde hareket zaten varsa atlar.
    func loadStarterPack(_ pack: StarterPack, into discipline: Discipline, context: ModelContext) {
        let existingNames = Set(discipline.skills.map { $0.name.lowercased() })
        let start = Date.now

        for (index, move) in pack.moves.enumerated() where !existingNames.contains(move.name.lowercased()) {
            // Liste `createdAt`'e göre sıralı; paketteki sıranın korunması için
            // her harekete birkaç milisaniye farklı bir zaman veriyoruz.
            let skill = Skill(
                name: move.name,
                targetNote: move.targetNote,
                createdAt: start.addingTimeInterval(Double(index) * 0.001)
            )
            context.insert(skill)
            skill.discipline = discipline
        }
    }

    // MARK: - Silme

    /// Hareketi, tüm denemelerini ve bu denemelerin diskteki dosyalarını siler.
    func delete(_ skill: Skill, from context: ModelContext) {
        // 1) Dosya adlarını, kayıtlar silinmeden ÖNCE topla.
        let files = skill.storedFiles

        // 2) Veritabanından sil. `.cascade` sayesinde denemeler de silinir.
        context.delete(skill)
        do {
            try context.save()
        } catch {
            // Kayıt silinemediyse dosyalara dokunma; yoksa videosu olmayan denemeler kalır.
            context.rollback()
            print("Hareket silinemedi: \(error)")
            return
        }

        // 3) Veritabanı başarıyla güncellendikten sonra diskteki dosyaları temizle.
        storage.deleteFiles(files)
    }

    func deletionMessage(for skill: Skill) -> String {
        let count = skill.entries.count
        guard count > 0 else { return "\"\(skill.name)\" silinecek." }
        return "\"\(skill.name)\" ve \(count) denemesi videolarıyla birlikte kalıcı olarak silinecek."
    }
}
