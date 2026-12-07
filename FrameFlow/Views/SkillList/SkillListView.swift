//
//  SkillListView.swift
//  FrameFlow
//

import SwiftUI
import SwiftData

/// Ekran 1: Bir branşın hareketleri.
struct SkillListView: View {
    let discipline: Discipline
    /// Branş silinmek istendiğinde çağrılır. Silmeyi bu sayfa değil, gezinme yığınını
    /// yöneten Branşlarım ekranı yapar: önce bu sayfayı kapatıp sonra silmesi gerekiyor.
    var onDeleteDiscipline: (() -> Void)? = nil

    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = SkillListViewModel()
    @State private var isConfirmingDisciplineDeletion = false

    /// `@Query` yerine doğrudan ilişkiyi kullanıyoruz: `@Model` nesneleri gözlemlenebilir
    /// olduğu için bu branşa hareket eklenince / silinince liste kendiliğinden yenilenir.
    private var skills: [Skill] { discipline.sortedSkills }

    var body: some View {
        Group {
            if skills.isEmpty {
                emptyState
            } else {
                skillList
            }
        }
        .navigationTitle(discipline.displayName)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                let missing = viewModel.missingPresetMoves(for: discipline)
                if missing.isEmpty || skills.isEmpty {
                    Button {
                        viewModel.formMode = .new(discipline)
                    } label: {
                        Label("Hareket ekle", systemImage: "plus")
                    }
                } else {
                    // Katalogda bu branşa yeni hazır hareketler eklendiyse (ya da bazıları
                    // silindiyse) onları tek dokunuşla geri getirme seçeneği.
                    Menu {
                        Button("Yeni hareket", systemImage: "square.and.pencil") {
                            viewModel.formMode = .new(discipline)
                        }
                        Button("Hazır hareketleri ekle (\(missing.count))", systemImage: "sparkles") {
                            withAnimation {
                                viewModel.loadPresetMoves(missing, into: discipline, context: modelContext)
                            }
                        }
                    } label: {
                        Label("Hareket ekle", systemImage: "plus")
                    }
                }
            }
            if onDeleteDiscipline != nil {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button("Branşı sil", systemImage: "trash", role: .destructive) {
                            isConfirmingDisciplineDeletion = true
                        }
                    } label: {
                        Label("Diğer", systemImage: "ellipsis")
                    }
                }
            }
        }
        .confirmationDialog(
            "Branş silinsin mi?",
            isPresented: $isConfirmingDisciplineDeletion,
            titleVisibility: .visible
        ) {
            Button("Sil", role: .destructive) {
                onDeleteDiscipline?()
            }
        } message: {
            Text(DisciplineListViewModel.deletionMessage(for: discipline))
        }
        .sensoryFeedback(.warning, trigger: isConfirmingDisciplineDeletion) { _, new in new }
        .sheet(item: $viewModel.formMode) { mode in
            SkillFormView(mode: mode)
        }
        .confirmationDialog(
            "Hareket silinsin mi?",
            isPresented: $viewModel.isConfirmingDeletion,
            titleVisibility: .visible,
            presenting: viewModel.skillPendingDeletion
        ) { skill in
            Button("Sil", role: .destructive) {
                withAnimation {
                    viewModel.delete(skill, from: modelContext)
                }
            }
        } message: { skill in
            Text(viewModel.deletionMessage(for: skill))
        }
    }

    // MARK: - Liste

    /// Önce çalışılan hareketler, sonra henüz başlanmamışlar. Kullanıcının asıl
    /// ilgilendiği şey üstte; boş hareketler altta sade bir liste olarak kalıyor.
    private var skillList: some View {
        let started = skills.filter { !$0.entries.isEmpty }
        let notStarted = skills.filter { $0.entries.isEmpty }

        return List {
            if !started.isEmpty {
                Section("Çalıştıkların") {
                    ForEach(started) { skillRow($0) }
                }
            }
            if !notStarted.isEmpty {
                Section("Henüz başlamadıkların") {
                    ForEach(notStarted) { skillRow($0) }
                }
            }
        }
    }

    private func skillRow(_ skill: Skill) -> some View {
        NavigationLink(value: skill) {
            SkillRowView(skill: skill)
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                viewModel.skillPendingDeletion = skill
            } label: {
                Label("Sil", systemImage: "trash")
            }
            Button {
                viewModel.formMode = .edit(skill)
            } label: {
                Label("Düzenle", systemImage: "pencil")
            }
            .tint(.gray)
        }
    }

    // MARK: - Boş durum

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Henüz hareket yok", systemImage: discipline.symbolName)
                .foregroundStyle(discipline.tint)
        } description: {
            Text("Çalıştığın hareketleri ekle; her birinin denemelerini ayrı takip et.")
        } actions: {
            let presetMoves = viewModel.presetMoves(for: discipline)
            if !presetMoves.isEmpty {
                Button("Hazır \(presetMoves.count) hareketle başla") {
                    withAnimation {
                        viewModel.loadPresetMoves(presetMoves, into: discipline, context: modelContext)
                    }
                }
                .buttonStyle(.borderedProminent)

                Button("Kendi hareketini ekle") {
                    viewModel.formMode = .new(discipline)
                }
            } else {
                Button("Hareket ekle") {
                    viewModel.formMode = .new(discipline)
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
}

#Preview {
    NavigationStack {
        SkillListView(discipline: SampleData.yoga)
    }
    .modelContainer(SampleData.container)
}
