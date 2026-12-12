//
//  SkillDetailView.swift
//  FrameFlow
//

import PhotosUI
import SwiftUI
import SwiftData

/// Ekran 2: Hareket detayı — denemeler ve "Yeni deneme".
struct SkillDetailView: View {
    let skill: Skill

    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = SkillDetailViewModel()

    /// En yeni deneme en üstte.
    private var entries: [PracticeEntry] { skill.sortedEntries.reversed() }

    var body: some View {
        Group {
            if skill.entries.isEmpty {
                emptyState
            } else {
                entryList
            }
        }
        .navigationTitle(skill.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    viewModel.isEditingSkill = true
                } label: {
                    Label("Hareketi düzenle", systemImage: "pencil")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomButtons
        }
        .navigationDestination(isPresented: $viewModel.isComparing) {
            ComparisonView(skill: skill)
        }
        .onChange(of: viewModel.pickerItem) {
            viewModel.handlePickedItem(for: skill)
        }
        .sheet(item: $viewModel.editorRequest) { request in
            EntryEditorView(request: request)
        }
        .sheet(isPresented: $viewModel.isEditingSkill) {
            SkillFormView(mode: .edit(skill))
        }
        .confirmationDialog(
            "Deneme silinsin mi?",
            isPresented: $viewModel.isConfirmingDeletion,
            titleVisibility: .visible,
            presenting: viewModel.entryPendingDeletion
        ) { entry in
            Button("Sil", role: .destructive) {
                withAnimation {
                    viewModel.delete(entry, from: modelContext)
                }
            }
        } message: { _ in
            Text("Deneme ve videosu kalıcı olarak silinecek.")
        }
    }

    // MARK: - Liste

    private var entryList: some View {
        List {
            if !skill.displayTargetNote.isEmpty {
                Section("Hedef") {
                    Label(skill.displayTargetNote, systemImage: "scope")
                }
            }

            Section("Denemeler (\(entries.count))") {
                ForEach(entries) { entry in
                    Button {
                        viewModel.editorRequest = .edit(entry)
                    } label: {
                        EntryRowView(entry: entry)
                    }
                    .tint(.primary)
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            viewModel.entryPendingDeletion = entry
                        } label: {
                            Label("Sil", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }

    // MARK: - Boş durum

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Henüz deneme yok", systemImage: "video.badge.plus")
        } description: {
            // Üçlü operatör (?:) iki düz metni `String` yapar ve çeviri kaybolur;
            // bu yüzden iki ayrı `Text` kullanıyoruz.
            if skill.displayTargetNote.isEmpty {
                Text("Galeriden bir antrenman videosu seçerek ilk denemeni ekle.")
            } else {
                Text(skill.displayTargetNote)
            }
        }
    }

    // MARK: - Alt düğmeler

    private var bottomButtons: some View {
        VStack(spacing: 10) {
            // İlk denemede, kullanıcı galeri seçicisini henüz tanımıyorken göster.
            if skill.entries.isEmpty {
                PhotoPrivacyNote()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            actionButtons
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }

    private var actionButtons: some View {
        AdaptiveButtonRow(spacing: 12) {
            // Karşılaştırma için en az iki deneme gerekir.
            if skill.entries.count >= 2 {
                Button {
                    viewModel.isComparing = true
                } label: {
                    Label("Karşılaştır", systemImage: "square.split.2x1")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }

            // PhotosPicker galeri izni istemez: kullanıcı sadece seçtiği videoyu bizimle paylaşır.
            // `.current`: videoyu kaydedildiği biçimde (çoğunlukla HEVC) al. Varsayılan `.automatic`
            // gerçek cihazda videoyu H.264'e dönüştürüp içe aktarmayı çok yavaşlatabilir.
            PhotosPicker(
                selection: $viewModel.pickerItem,
                matching: .videos,
                preferredItemEncoding: .current
            ) {
                Label("Yeni deneme", systemImage: "video.badge.plus")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .controlSize(.large)
    }
}

#Preview {
    NavigationStack {
        SkillDetailView(skill: SampleData.yoga.sortedSkills[0])
    }
    .modelContainer(SampleData.container)
}
