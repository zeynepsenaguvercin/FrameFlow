//
//  ComparisonView.swift
//  FrameFlow
//

import SwiftUI

/// Ekran 3: İki denemeyi pozun anına göre hizalı karşılaştırma.
struct ComparisonView: View {
    let skill: Skill
    /// İsteğe bağlı başlangıç çifti; verilmezse ilk ve son deneme.
    var from: PracticeEntry? = nil
    var to: PracticeEntry? = nil

    /// ViewModel `init` içinde DEĞİL, ekran göründüğünde oluşturulur.
    /// SwiftUI bir view'ın `init`'ini ekran her yeniden çizildiğinde tekrar çağırabilir;
    /// orada iki `AVPlayer` kurmak her seferinde boşa oynatıcı yaratırdı.
    @State private var viewModel: ComparisonViewModel?

    var body: some View {
        Group {
            if let viewModel {
                ComparisonContentView(viewModel: viewModel)
            } else {
                ContentUnavailableView(
                    "Karşılaştıracak deneme yok",
                    systemImage: "square.split.2x1",
                    description: Text("Karşılaştırmak için bu harekete en az iki deneme ekle.")
                )
            }
        }
        .navigationTitle("Karşılaştır")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if viewModel == nil {
                viewModel = ComparisonViewModel(skill: skill, from: from, to: to)
            }
        }
        .onDisappear {
            viewModel?.teardown()
            viewModel = nil
        }
    }
}

/// Karşılaştırma ekranının asıl içeriği.
private struct ComparisonContentView: View {
    @Bindable var viewModel: ComparisonViewModel

    var body: some View {
        VStack(spacing: 12) {
            pairPicker

            Picker("Görünüm", selection: $viewModel.mode) {
                ForEach(ComparisonViewModel.Mode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            if let manager = viewModel.manager {
                Group {
                    switch viewModel.mode {
                    case .split:
                        SplitComparisonView(viewModel: viewModel, manager: manager)
                    case .ghost:
                        GhostComparisonView(viewModel: viewModel, manager: manager)
                    }
                }
                .frame(maxHeight: .infinity)

                if viewModel.mode == .ghost {
                    GhostControlsView(viewModel: viewModel)
                }

                ComparisonControlsView(manager: manager)
            }
        }
        .padding()
    }

    // MARK: - Deneme seçimi

    private var pairPicker: some View {
        HStack(spacing: 12) {
            entryMenu(letter: "A", selection: $viewModel.entryA, color: .blue)
            Image(systemName: "arrow.left.arrow.right")
                .foregroundStyle(.secondary)
            entryMenu(letter: "B", selection: $viewModel.entryB, color: .orange)
        }
    }

    private func entryMenu(letter: String, selection: Binding<PracticeEntry>, color: Color) -> some View {
        Menu {
            Picker("Deneme \(letter)", selection: selection) {
                ForEach(viewModel.entries) { entry in
                    Text(viewModel.longLabel(for: entry))
                        .tag(entry)
                }
            }
        } label: {
            HStack(spacing: 6) {
                EntryBadge(letter: letter, color: color)
                Text(viewModel.shortLabel(for: selection.wrappedValue))
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Image(systemName: "chevron.down")
                    .font(.caption)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.quaternary.opacity(0.5), in: Capsule())
        }
        .tint(.primary)
    }
}

/// Videoların köşesindeki "A" / "B" etiketi.
struct EntryBadge: View {
    let letter: String
    let color: Color

    var body: some View {
        Text(letter)
            .font(.caption.bold())
            .foregroundStyle(.white)
            .frame(width: 22, height: 22)
            .background(color, in: Circle())
    }
}
