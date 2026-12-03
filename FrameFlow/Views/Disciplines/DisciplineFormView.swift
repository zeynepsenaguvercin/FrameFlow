//
//  DisciplineFormView.swift
//  FrameFlow
//

import SwiftUI

/// "Branş ekle" sayfası: hazır branşlardan biri seçilir ya da yeni isim yazılır.
struct DisciplineFormView: View {
    /// Zaten eklenmiş hazır branşların anahtarları (listede tekrar gösterilmez).
    let existingPresetKeys: Set<String>
    /// Zaten var olan branşların ekrandaki adları (aynı adla ikinci branş eklenmesin).
    let existingNames: [String]
    /// Seçim yapılınca çağrılır. Kaydetme işi ViewModel'de; bu view sadece seçimi bildirir.
    let onSelect: (DisciplineChoice) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var customName = ""

    private var trimmedCustomName: String {
        customName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func nameExists(_ name: String) -> Bool {
        existingNames.contains { $0.caseInsensitiveCompare(name) == .orderedSame }
    }

    private var availablePresets: [DisciplinePreset] {
        PresetCatalog.disciplines.filter { !existingPresetKeys.contains($0.key) }
    }

    var body: some View {
        NavigationStack {
            Form {
                if !availablePresets.isEmpty {
                    Section("Hazır branşlar") {
                        ForEach(availablePresets) { preset in
                            Button {
                                select(.preset(preset))
                            } label: {
                                HStack {
                                    Label {
                                        Text(preset.name.resolved)
                                    } icon: {
                                        Image(systemName: preset.symbolName)
                                            .foregroundStyle(Color.accentColor)
                                    }
                                    Spacer()
                                    Text("\(preset.moves.count) hazır hareket")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            // Düğme metni varsayılan olarak vurgu renginde (mavi) çizilir;
                            // satır bir liste öğesi gibi görünsün diye normal metin rengi.
                            .tint(.primary)
                        }
                    }
                }

                Section {
                    TextField("Örn. Kontorsiyon", text: $customName)
                        .textInputAutocapitalization(.sentences)
                        .submitLabel(.done)
                        .onSubmit(addCustom)
                    Button("Ekle", action: addCustom)
                        .disabled(trimmedCustomName.isEmpty || nameExists(trimmedCustomName))
                } header: {
                    Text("Kendi branşın")
                } footer: {
                    if nameExists(trimmedCustomName) {
                        Text("Bu branş zaten var.")
                    }
                }
            }
            .navigationTitle("Branş ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { dismiss() }
                }
            }
        }
    }

    private func addCustom() {
        guard !trimmedCustomName.isEmpty, !nameExists(trimmedCustomName) else { return }
        select(.custom(trimmedCustomName))
    }

    private func select(_ choice: DisciplineChoice) {
        onSelect(choice)
        dismiss()
    }
}

#Preview {
    DisciplineFormView(existingPresetKeys: ["pilates"], existingNames: ["Pilates"]) { _ in }
}
