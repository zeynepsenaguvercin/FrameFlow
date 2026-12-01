//
//  DisciplineListViewModel.swift
//  FrameFlow
//

import SwiftUI
import SwiftData

/// "Branşlarım" ana sayfasının mantığı ve ekran durumu.
@Observable
final class DisciplineListViewModel {
    /// Gezinme yığını. Yeni branş eklenince doğrudan o branşın sayfasına geçmek için.
    var path = NavigationPath()

    var isAddingDiscipline = false

    var disciplinePendingDeletion: Discipline?
    var isConfirmingDeletion: Bool {
        get { disciplinePendingDeletion != nil }
        set { if !newValue { disciplinePendingDeletion = nil } }
    }

    var disciplineBeingRenamed: Discipline?
    var renameText = ""
    var isRenaming: Bool {
        get { disciplineBeingRenamed != nil }
        set { if !newValue { disciplineBeingRenamed = nil } }
    }

    private let storage: VideoStorageService

    init(storage: VideoStorageService = .shared) {
        self.storage = storage
    }

    // MARK: - Ekleme

    /// Seçilen branşı ekler ve sayfasını açar. Aynı isimde branş varsa onu açar.
    func add(_ preset: DisciplinePreset, existing disciplines: [Discipline], into context: ModelContext) {
        if let existing = disciplines.first(where: { $0.name.caseInsensitiveCompare(preset.name) == .orderedSame }) {
            path.append(existing)
            return
        }
        let discipline = Discipline(name: preset.name, symbolName: preset.symbolName)
        context.insert(discipline)
        path.append(discipline)
    }

    // MARK: - Yeniden adlandırma

    func startRenaming(_ discipline: Discipline) {
        renameText = discipline.name
        disciplineBeingRenamed = discipline
    }

    func commitRename() {
        let trimmed = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
        if let discipline = disciplineBeingRenamed, !trimmed.isEmpty {
            discipline.name = trimmed
        }
        disciplineBeingRenamed = nil
    }

    // MARK: - Silme

    /// Branşı, tüm hareketlerini, denemelerini ve videolarını siler.
    func delete(_ discipline: Discipline, from context: ModelContext) {
        let files = discipline.storedFiles   // 1) Dosya adlarını önce topla.
        context.delete(discipline)           // 2) Zincirleme cascade ile hepsini sil.
        do {
            try context.save()
        } catch {
            context.rollback()
            print("Branş silinemedi: \(error)")
            return
        }
        storage.deleteFiles(files)           // 3) Kayıt başarılıysa diski temizle.
    }

    // MARK: - Görünüm metinleri

    func summary(for discipline: Discipline) -> String {
        let count = discipline.skills.count
        guard count > 0 else { return "Henüz hareket yok" }
        guard let last = discipline.lastPracticeDate else { return "\(count) hareket" }
        // Kısaltılmış birimler ("13 dk. önce") satırın tek satıra sığmasına yardım eder.
        return "\(count) hareket · \(last.formatted(.relative(presentation: .named, unitsStyle: .abbreviated)))"
    }

    func deletionMessage(for discipline: Discipline) -> String {
        let count = discipline.skills.count
        guard count > 0 else { return "\"\(discipline.name)\" silinecek." }
        return "\"\(discipline.name)\" ve içindeki \(count) hareket, tüm denemeleri ve videolarıyla birlikte kalıcı olarak silinecek."
    }
}
