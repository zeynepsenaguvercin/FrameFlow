//
//  StarRatingView.swift
//  FrameFlow
//

import SwiftUI

/// 1–5 yıldız. `rating` bağlaması (Binding) verilirse dokunarak değiştirilebilir.
struct StarRatingView: View {
    let rating: Int
    var onChange: ((Int) -> Void)?
    var size: Font = .title2

    var body: some View {
        HStack(spacing: onChange == nil ? 2 : 12) {
            ForEach(1...5, id: \.self) { value in
                let star = Image(systemName: value <= rating ? "star.fill" : "star")
                    .foregroundStyle(value <= rating ? .yellow : .secondary)

                if let onChange {
                    Button {
                        onChange(value)
                    } label: {
                        star
                    }
                    .buttonStyle(.plain)
                } else {
                    star
                }
            }
        }
        .font(size)
        .accessibilityElement()
        .accessibilityLabel("Puan")
        .accessibilityValue("5 üzerinden \(rating)")
        .accessibilityAdjustableAction { direction in
            guard let onChange else { return }
            switch direction {
            case .increment: onChange(min(5, rating + 1))
            case .decrement: onChange(max(1, rating - 1))
            @unknown default: break
            }
        }
    }
}

extension StarRatingView {
    /// Düzenlenebilir sürüm.
    init(rating: Binding<Int>, size: Font = .title2) {
        self.init(rating: rating.wrappedValue, onChange: { rating.wrappedValue = $0 }, size: size)
    }
}
