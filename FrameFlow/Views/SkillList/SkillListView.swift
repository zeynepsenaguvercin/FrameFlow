//
//  SkillListView.swift
//  FrameFlow
//

import SwiftUI
import SwiftData

/// Ekran 1: Bir branşın hareketleri.
struct SkillListView: View {
    let discipline: Discipline

    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = SkillListViewModel()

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
        .navigationTitle(discipline.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    viewModel.formMode = .new(discipline)
                } label: {
                    Label("Hareket ekle", systemImage: "plus")
                }
            }
        }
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

    private var skillList: some View {
        List(skills) { skill in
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
                .tint(.indigo)
            }
        }
    }

    // MARK: - Boş durum

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Henüz hareket yok", systemImage: discipline.symbolName)
        } description: {
            Text("Çalıştığın hareketleri ekle; her birinin denemelerini ayrı takip et.")
        } actions: {
            if let pack = viewModel.starterPack(for: discipline) {
                Button("Hazır \(pack.moves.count) hareketle başla") {
                    withAnimation {
                        viewModel.loadStarterPack(pack, into: discipline, context: modelContext)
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
