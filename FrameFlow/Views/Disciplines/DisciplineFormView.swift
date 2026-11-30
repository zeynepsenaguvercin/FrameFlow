//
//  DisciplineFormView.swift
//  FrameFlow
//

import SwiftUI

/// "Branş ekle" sayfası: hazır branşlardan biri seçilir ya da yeni isim yazılır.
struct DisciplineFormView: View {
    let existingNames: [String]
    /// Seçim yapılınca çağrılır. Kaydetme işi ViewModel'de; bu view sadece seçimi bildirir.
    let onSelect: (DisciplinePreset) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var customName = ""

    private var trimmedCustomName: String {
        customName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func exists(_ name: String) -> Bool {
        existingNames.contains { $0.caseInsensitiveCompare(name) == .orderedSame }
    }

    private var availablePresets: [DisciplinePreset] {
        DisciplinePreset.all.filter { !exists($0.name) }
    }

    var body: some View {
        NavigationStack {
            Form {
                if !availablePresets.isEmpty {
                    Section("Hazır branşlar") {
                        ForEach(availablePresets) { preset in
                            Button {
                                select(preset)
                            } label: {
                                HStack {
                                    Label {
                                        Text(preset.name).foregroundStyle(.primary)
                                    } icon: {
                                        Image(systemName: preset.symbolName)
                                    }
                                    Spacer()
                                    if let pack = preset.starterPack {
                                        Text("\(pack.moves.count) hazır hareket")
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }

                Section {
                    TextField("Örn. Kontorsiyon", text: $customName)
                        .textInputAutocapitalization(.sentences)
                        .submitLabel(.done)
                        .onSubmit(addCustom)
                    Button("Ekle", action: addCustom)
                        .disabled(trimmedCustomName.isEmpty || exists(trimmedCustomName))
                } header: {
                    Text("Kendi branşın")
                } footer: {
                    if exists(trimmedCustomName) {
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
        guard !trimmedCustomName.isEmpty, !exists(trimmedCustomName) else { return }
        select(.custom(named: trimmedCustomName))
    }

    private func select(_ preset: DisciplinePreset) {
        onSelect(preset)
        dismiss()
    }
}

#Preview {
    DisciplineFormView(existingNames: ["Pilates"]) { _ in }
}
