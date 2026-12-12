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
    /// - Returns: Bu kayıtla "Ustalaşıldı"ya geçen hareket (kutlama için); yoksa `nil`.
    ///   Yalnızca en az bir denemesi olan mevcut hareketler kutlanır: kanıtı olmayan
    ///   bir "ustalık" kutlanacak bir an değil.
    @discardableResult
    func save(for mode: SkillFormMode, in context: ModelContext) -> Skill? {
        switch mode {
        case .new(let discipline):
            let skill = Skill(name: trimmedName, status: status, targetNote: trimmedTargetNote)
            context.insert(skill)
            skill.discipline = discipline
            context.saveNow("Hareket")
            return nil
        case .edit(let skill):
            let becameMastered = skill.status != .mastered && status == .mastered && !skill.entries.isEmpty
            // Hazır bir hareketin adı/notu değişmediyse alanı boş bırakırız: böylece
            // dil değişince katalogdan çevirisi gelmeye devam eder. Değiştiyse artık
            // kullanıcının kendi metnidir ve olduğu gibi saklanır.
            let preset = skill.preset
            skill.name = preset?.name.matches(trimmedName) == true ? "" : trimmedName
            skill.targetNote = preset?.note.matches(trimmedTargetNote) == true ? "" : trimmedTargetNote
            skill.status = status
            guard context.saveNow("Hareket") else { return nil }
            return becameMastered ? skill : nil
        }
    }
}
