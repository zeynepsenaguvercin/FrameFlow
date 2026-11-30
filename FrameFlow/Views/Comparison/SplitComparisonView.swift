//
//  SplitComparisonView.swift
//  FrameFlow
//

import AVFoundation
import SwiftUI

/// Bölünmüş görünüm: iki video yan yana (dikey videolar) ya da alt alta (yatay videolar).
struct SplitComparisonView: View {
    let viewModel: ComparisonViewModel
    let manager: VideoComparisonManager

    var body: some View {
        // `AnyLayout`: aynı içeriği, düzeni değiştirerek ve animasyonla gösterebilmek için.
        let layout = viewModel.stacksVertically
            ? AnyLayout(VStackLayout(spacing: 8))
            : AnyLayout(HStackLayout(spacing: 8))

        layout {
            tile(player: manager.playerA, letter: "A", color: .blue)
            tile(player: manager.playerB, letter: "B", color: .orange)
        }
        .animation(.default, value: viewModel.stacksVertically)
    }

    private func tile(player: AVPlayer, letter: String, color: Color) -> some View {
        PlayerView(player: player)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(alignment: .topLeading) {
                EntryBadge(letter: letter, color: color)
                    .padding(8)
            }
    }
}
