//
//  EntryEditorView.swift
//  FrameFlow
//

import SwiftUI
import SwiftData

/// Yeni deneme / deneme düzenleme akışının kabı: adımlar arasında geçiş yapar.
struct EntryEditorView: View {
    @State private var viewModel: EntryEditorViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    init(request: EntryEditorRequest) {
        _viewModel = State(initialValue: EntryEditorViewModel(request: request))
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(viewModel.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { toolbarContent }
        }
        // Yanlışlıkla aşağı kaydırıp kapatınca kopyalanan video çöpte kalmasın:
        // kapatmak için "Vazgeç" ya da "Kaydet" gerekir.
        .interactiveDismissDisabled()
        .task { await viewModel.start() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.step {
        case .importing:
            VStack(spacing: 24) {
                ProgressView("Video hazırlanıyor…")
                PhotoPrivacyNote()
                    .padding(.horizontal, 32)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let message):
            ContentUnavailableView(
                "Video açılamadı",
                systemImage: "exclamationmark.triangle",
                description: Text(message)
            )
        case .marking:
            if let player = viewModel.player {
                KeyMomentStepView(viewModel: viewModel, player: player)
            }
        case .details:
            EntryDetailsStepView(viewModel: viewModel)
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            if viewModel.isOnDetailsStep {
                Button("Geri") { viewModel.goToMarking() }
            } else {
                Button("Vazgeç") {
                    viewModel.cancel()
                    dismiss()
                }
            }
        }
        ToolbarItem(placement: .confirmationAction) {
            switch viewModel.step {
            case .marking:
                Button("İleri") { viewModel.goToDetails() }
            case .details:
                Button("Kaydet") {
                    Task {
                        await viewModel.save(in: modelContext)
                        dismiss()
                    }
                }
                .disabled(viewModel.isSaving)
            case .importing, .failed:
                EmptyView()
            }
        }
    }
}
