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

    /// Branşın hazır hareketleri (kullanıcının kendi branşında boş).
    func presetMoves(for discipline: Discipline) -> [PresetMove] {
        discipline.preset?.moves ?? []
    }

    /// Branşta henüz bulunmayan hazır hareketler.
    func missingPresetMoves(for discipline: Discipline) -> [PresetMove] {
        let existingKeys = Set(discipline.skills.compactMap(\.presetKey))
        return presetMoves(for: discipline).filter { !existingKeys.contains($0.key) }
    }

    /// Hazır hareketleri branşa ekler; zaten eklenmiş olanları (aynı anahtar) atlar.
    func loadPresetMoves(_ moves: [PresetMove], into discipline: Discipline, context: ModelContext) {
        let existingKeys = Set(discipline.skills.compactMap(\.presetKey))
        let start = Date.now

        for (index, move) in moves.enumerated() where !existingKeys.contains(move.key) {
            // Liste `createdAt`'e göre sıralı; paketteki sıranın korunması için
            // her harekete birkaç milisaniye farklı bir zaman veriyoruz.
            // Ad ve not boş: o anki dilde katalogdan gelecekler.
            let skill = Skill(
                name: "",
                presetKey: move.key,
                createdAt: start.addingTimeInterval(Double(index) * 0.001)
            )
            context.insert(skill)
            skill.discipline = discipline
        }
        context.saveNow("Hazır hareketler")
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
        guard count > 0 else { return String(localized: "\"\(skill.displayName)\" silinecek.") }
        return String(localized: "\"\(skill.displayName)\" ve \(count) denemesi videolarıyla birlikte kalıcı olarak silinecek.")
    }
}
