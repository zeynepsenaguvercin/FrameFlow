//
//  DisciplineListViewModel.swift
//  FrameFlow
//

import SwiftUI
import SwiftData

/// "Branş ekle" ekranındaki seçim: hazır bir branş ya da kullanıcının yazdığı bir ad.
enum DisciplineChoice {
    case preset(DisciplinePreset)
    case custom(String)
}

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

    /// Seçilen branşı ekler ve sayfasını açar. Zaten varsa onu açar.
    func add(_ choice: DisciplineChoice, existing disciplines: [Discipline], into context: ModelContext) {
        let discipline: Discipline
        switch choice {
        case .preset(let preset):
            if let existing = disciplines.first(where: { $0.presetKey == preset.key }) {
                path.append(existing)
                return
            }
            // Ad boş: o anki dilde katalogdan gelecek.
            discipline = Discipline(name: "", symbolName: preset.symbolName, presetKey: preset.key)

        case .custom(let name):
            if let existing = disciplines.first(where: { $0.displayName.caseInsensitiveCompare(name) == .orderedSame }) {
                path.append(existing)
                return
            }
            discipline = Discipline(name: name, symbolName: DisciplinePreset.customSymbolName)
        }
        context.insert(discipline)
        path.append(discipline)
    }

    // MARK: - Yeniden adlandırma

    func startRenaming(_ discipline: Discipline) {
        renameText = discipline.displayName
        disciplineBeingRenamed = discipline
    }

    func commitRename() {
        let trimmed = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
        if let discipline = disciplineBeingRenamed, !trimmed.isEmpty {
            // Hazır adla aynıysa boş bırak: dil değişince çevirisi gelmeye devam etsin.
            discipline.name = discipline.preset?.name.matches(trimmed) == true ? "" : trimmed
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
        guard count > 0 else { return String(localized: "Henüz hareket yok") }
        let moves = String(localized: "\(count) hareket")
        guard let last = discipline.lastPracticeDate else { return moves }
        // Kısaltılmış birimler ("13 dk. önce") satırın tek satıra sığmasına yardım eder.
        return "\(moves) · \(last.formatted(.relative(presentation: .named, unitsStyle: .abbreviated)))"
    }

    func deletionMessage(for discipline: Discipline) -> String {
        let count = discipline.skills.count
        guard count > 0 else { return String(localized: "\"\(discipline.displayName)\" silinecek.") }
        return String(localized: "\"\(discipline.displayName)\" ve içindeki \(count) hareket, tüm denemeleri ve videolarıyla birlikte kalıcı olarak silinecek.")
    }
}
