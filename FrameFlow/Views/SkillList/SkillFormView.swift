//
//  SkillFormView.swift
//  FrameFlow
//

import SwiftUI
import SwiftData

/// Hareket ekleme / düzenleme formu.
struct SkillFormView: View {
    let mode: SkillFormMode

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var draft: SkillDraft
    /// Kayıtla "Ustalaşıldı"ya geçen hareket: kutlama ekranı açılır, kapanınca form da kapanır.
    @State private var celebratingSkill: Skill?

    init(mode: SkillFormMode) {
        self.mode = mode
        switch mode {
        case .new: _draft = State(initialValue: SkillDraft())
        case .edit(let skill): _draft = State(initialValue: SkillDraft(skill: skill))
        }
    }

    private var title: String {
        switch mode {
        case .new: String(localized: "Yeni hareket")
        case .edit: String(localized: "Hareketi düzenle")
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Hareketin adı", text: $draft.name)
                        .textInputAutocapitalization(.sentences)
                }

                Section("Seviye") {
                    Picker("Seviye", selection: $draft.status) {
                        ForEach(SkillStatus.allCases) { status in
                            Text(status.title).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }

                Section("Hedef") {
                    TextField("Neye dikkat ediyorsun?", text: $draft.targetNote, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") {
                        if let mastered = draft.save(for: mode, in: modelContext) {
                            celebratingSkill = mastered
                        } else {
                            dismiss()
                        }
                    }
                    .disabled(!draft.isValid)
                }
            }
        }
        .fullScreenCover(item: $celebratingSkill, onDismiss: { dismiss() }) { skill in
            MasteryCelebrationView(skill: skill)
        }
    }
}

#Preview {
    SkillFormView(mode: .new(SampleData.yoga))
        .modelContainer(SampleData.container)
}
