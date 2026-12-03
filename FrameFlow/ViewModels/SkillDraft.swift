//
//  SkillDraft.swift
//  FrameFlow
//

import Foundation
import SwiftData

/// Hareket formunun geçici taslağı.
///
/// Form doğrudan `Skill` nesnesini düzenleseydi, kullanıcı "Vazgeç"e bastığında bile
/// yazdıkları veritabanına geçmiş olurdu (SwiftData değişiklikleri otomatik kaydeder).
/// Bu yüzden form bir taslak (`struct`) üzerinde çalışır; sadece "Kaydet"te modele aktarılır.
struct SkillDraft {
    var name: String = ""
    var status: SkillStatus = .learning
    var targetNote: String = ""

    init() {}

    init(skill: Skill) {
        name = skill.displayName
        status = skill.status
        targetNote = skill.displayTargetNote
    }

    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var trimmedTargetNote: String { targetNote.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Kaydetmek için en az bir isim gerekir.
    var isValid: Bool { !trimmedName.isEmpty }

    /// Taslağı forma göre yeni bir hareket olarak ekler ya da mevcut hareketi günceller.
    func save(for mode: SkillFormMode, in context: ModelContext) {
        switch mode {
        case .new(let discipline):
            let skill = Skill(name: trimmedName, status: status, targetNote: trimmedTargetNote)
            context.insert(skill)
            skill.discipline = discipline
        case .edit(let skill):
            // Hazır bir hareketin adı/notu değişmediyse alanı boş bırakırız: böylece
            // dil değişince katalogdan çevirisi gelmeye devam eder. Değiştiyse artık
            // kullanıcının kendi metnidir ve olduğu gibi saklanır.
            let preset = skill.preset
            skill.name = preset?.name.matches(trimmedName) == true ? "" : trimmedName
            skill.targetNote = preset?.note.matches(trimmedTargetNote) == true ? "" : trimmedTargetNote
            skill.status = status
        }
    }
}
