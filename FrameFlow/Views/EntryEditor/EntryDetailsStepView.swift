//
//  EntryDetailsStepView.swift
//  FrameFlow
//

import SwiftUI

/// Adım 2: Tarih, puan ve not.
struct EntryDetailsStepView: View {
    /// `@Bindable`: `@Observable` bir nesnenin özelliklerine `$` ile bağlanabilmek için.
    @Bindable var viewModel: EntryEditorViewModel

    var body: some View {
        Form {
            Section {
                DatePicker("Tarih", selection: $viewModel.date, in: ...Date.now, displayedComponents: .date)
            }

            Section("Nasıldı?") {
                StarRatingView(rating: $viewModel.rating)
                    .sensoryFeedback(.selection, trigger: viewModel.rating)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
            }

            Section("Not") {
                TextField("Neyi fark ettin?", text: $viewModel.note, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section {
                LabeledContent("Pozun anı", value: viewModel.keyMoment?.timecode ?? String(localized: "İşaretlenmedi"))
                LabeledContent("Aralık", value: rangeText)
            } footer: {
                Text("Değiştirmek için Geri'ye dokun.")
            }
        }
    }

    private var rangeText: String {
        guard viewModel.trimStart != nil || viewModel.trimEnd != nil else { return String(localized: "Tüm video") }
        let start = viewModel.trimStart ?? 0
        let end = viewModel.trimEnd ?? viewModel.duration
        return "\(start.timecode) – \(end.timecode)"
    }
}
