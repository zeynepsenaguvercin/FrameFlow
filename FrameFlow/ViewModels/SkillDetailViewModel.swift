//
//  SkillDetailViewModel.swift
//  FrameFlow
//

import Foundation
import PhotosUI
import SwiftData
import SwiftUI

/// Hareket detay ekranının mantığı ve ekran durumu.
@Observable
final class SkillDetailViewModel {
    /// PhotosPicker'ın seçimi. Seçim gelince düzenleyiciyi açıp sıfırlarız.
    var pickerItem: PhotosPickerItem?
    /// Açık olan deneme düzenleyici.
    var editorRequest: EntryEditorRequest?
    var isEditingSkill = false
    var isComparing = false

    var entryPendingDeletion: PracticeEntry?
    var isConfirmingDeletion: Bool {
        get { entryPendingDeletion != nil }
        set { if !newValue { entryPendingDeletion = nil } }
    }

    private let storage: VideoStorageService

    init(storage: VideoStorageService = .shared) {
        self.storage = storage
    }

    func handlePickedItem(for skill: Skill) {
        guard let pickerItem else { return }
        editorRequest = .new(skill: skill, item: pickerItem)
        // Aynı videoyu tekrar seçebilmek için seçimi temizle.
        self.pickerItem = nil
    }

    /// Denemeyi ve diskteki video / küçük resmini siler.
    func delete(_ entry: PracticeEntry, from context: ModelContext) {
        let files = entry.storedFiles
        context.delete(entry)
        do {
            try context.save()
        } catch {
            context.rollback()
            print("Deneme silinemedi: \(error)")
            return
        }
        storage.deleteFiles([files])
    }
}
