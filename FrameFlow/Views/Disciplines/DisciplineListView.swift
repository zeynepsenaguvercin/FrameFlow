//
//  DisciplineListView.swift
//  FrameFlow
//

import SwiftUI
import SwiftData

/// Ana sayfa: "Branşlarım".
struct DisciplineListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Discipline.createdAt) private var disciplines: [Discipline]
    @State private var viewModel = DisciplineListViewModel()

    var body: some View {
        // `path` sayesinde kod içinden de sayfa açabiliyoruz (yeni branş eklenince).
        NavigationStack(path: $viewModel.path) {
            Group {
                if disciplines.isEmpty {
                    emptyState
                } else {
                    disciplineList
                }
            }
            .navigationTitle("Branşlarım")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.isAddingDiscipline = true
                    } label: {
                        Label("Branş ekle", systemImage: "plus")
                    }
                }
            }
            // Tüm sayfa geçişleri kökte tanımlı: hangi değer gelirse hangi ekran açılır.
            .navigationDestination(for: Discipline.self) { discipline in
                SkillListView(discipline: discipline) {
                    viewModel.deleteAfterLeavingPage(discipline, from: modelContext)
                }
            }
            .navigationDestination(for: Skill.self) { skill in
                SkillDetailView(skill: skill)
            }
            .sheet(isPresented: $viewModel.isAddingDiscipline) {
                DisciplineFormView(
                    existingPresetKeys: Set(disciplines.compactMap(\.presetKey)),
                    existingNames: disciplines.map(\.displayName)
                ) { choice in
                    viewModel.add(choice, existing: disciplines, into: modelContext)
                }
            }
            .confirmationDialog(
                "Branş silinsin mi?",
                isPresented: $viewModel.isConfirmingDeletion,
                titleVisibility: .visible,
                presenting: viewModel.disciplinePendingDeletion
            ) { discipline in
                Button("Sil", role: .destructive) {
                    withAnimation {
                        viewModel.delete(discipline, from: modelContext)
                    }
                }
            } message: { discipline in
                Text(DisciplineListViewModel.deletionMessage(for: discipline))
            }
            .alert("Branşı yeniden adlandır", isPresented: $viewModel.isRenaming) {
                TextField("Branş adı", text: $viewModel.renameText)
                Button("Kaydet") { viewModel.commitRename() }
                Button("Vazgeç", role: .cancel) {}
            }
        }
    }

    private var disciplineList: some View {
        // `List` yerine `ScrollView` + `LazyVStack`: kartlar serbestçe tasarlanabiliyor.
        // `Lazy`: kart ancak ekrana yaklaşınca oluşturulur (küçük resimler gereksiz yüklenmez).
        ScrollView {
            LazyVStack(spacing: 14) {
                ForEach(viewModel.ordered(disciplines)) { discipline in
                    NavigationLink(value: discipline) {
                        DisciplineCardView(discipline: discipline, summary: viewModel.summary(for: discipline))
                    }
                    .buttonStyle(.plain)
                    // Kaydırarak silme yalnızca `List` satırlarında var; kartlarda basılı tutunca
                    // açılan menü kullanılır.
                    .contextMenu {
                        Button {
                            viewModel.startRenaming(discipline)
                        } label: {
                            Label("Yeniden adlandır", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            viewModel.disciplinePendingDeletion = discipline
                        } label: {
                            Label("Sil", systemImage: "trash")
                        }
                    }
                }
            }
            .padding()
        }
        .progressiveEdgeBlur()
        // Bilerek gradyan yok: renk branş kartlarından geliyor.
        .background(Color(.systemGroupedBackground))
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Hangi branşı çalışıyorsun?", systemImage: "figure.yoga")
        } description: {
            Text("Bir branş ekle; hareketlerini ve denemelerini onun altında takip et.")
        } actions: {
            Button("Branş ekle") {
                viewModel.isAddingDiscipline = true
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

#Preview("Örnek veri") {
    DisciplineListView()
        .modelContainer(SampleData.container)
}

#Preview("Boş") {
    DisciplineListView()
        .modelContainer(for: [Discipline.self, Skill.self, PracticeEntry.self], inMemory: true)
}
