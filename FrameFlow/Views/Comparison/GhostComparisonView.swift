//
//  GhostComparisonView.swift
//  FrameFlow
//

import SwiftUI

/// Hayalet görünüm: A altta, B üstte yarı saydam. B parmakla kaydırılıp büyütülerek hizalanır.
struct GhostComparisonView: View {
    @Bindable var viewModel: ComparisonViewModel
    let manager: VideoComparisonManager

    // Hareket sürerken anlık değerler; parmak kalkınca ViewModel'e işlenir.
    // `@GestureState` hareket bitince kendiliğinden başlangıç değerine döner.
    @GestureState private var dragTranslation: CGSize = .zero
    @GestureState private var pinchMagnification: CGFloat = 1

    var body: some View {
        ZStack {
            PlayerView(player: manager.playerA)

            PlayerView(player: manager.playerB, isTransparent: true)
                .scaleEffect(x: viewModel.isMirrored ? -1 : 1, y: 1)
                .scaleEffect(viewModel.overlayScale * pinchMagnification)
                .offset(
                    x: viewModel.overlayOffset.width + dragTranslation.width,
                    y: viewModel.overlayOffset.height + dragTranslation.height
                )
                .opacity(viewModel.overlayOpacity)
                .allowsHitTesting(false)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .contentShape(Rectangle())
        .gesture(dragGesture.simultaneously(with: pinchGesture))
        .overlay(alignment: .topLeading) {
            HStack(spacing: 6) {
                EntryBadge(letter: "A", color: .blue)
                Text("alt")
                EntryBadge(letter: "B", color: .orange)
                Text("üst")
            }
            .font(.caption2)
            .foregroundStyle(.white)
            .padding(6)
            .background(.black.opacity(0.4), in: Capsule())
            .padding(8)
        }
    }

    private var dragGesture: some Gesture {
        DragGesture()
            .updating($dragTranslation) { value, state, _ in
                state = value.translation
            }
            .onEnded { value in
                viewModel.overlayOffset.width += value.translation.width
                viewModel.overlayOffset.height += value.translation.height
            }
    }

    private var pinchGesture: some Gesture {
        MagnifyGesture()
            .updating($pinchMagnification) { value, state, _ in
                state = value.magnification
            }
            .onEnded { value in
                viewModel.overlayScale = min(max(viewModel.overlayScale * value.magnification, 0.5), 3)
            }
    }
}

/// Hayalet moduna özel ayarlar: saydamlık, ayna, hizalamayı sıfırlama.
struct GhostControlsView: View {
    @Bindable var viewModel: ComparisonViewModel

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                EntryBadge(letter: "A", color: .blue)
                Slider(value: $viewModel.overlayOpacity, in: 0...1)
                    .accessibilityLabel("B'nin saydamlığı")
                EntryBadge(letter: "B", color: .orange)
            }

            HStack {
                Toggle(isOn: $viewModel.isMirrored) {
                    Label("Ayna", systemImage: "arrow.left.and.right.righttriangle.left.righttriangle.right")
                }
                .toggleStyle(.button)

                Spacer()

                Button("Hizalamayı sıfırla", systemImage: "arrow.counterclockwise") {
                    withAnimation { viewModel.resetAlignment() }
                }
                .disabled(!viewModel.isAlignmentChanged)
            }
            .font(.subheadline)

            Text("B'yi parmağınla kaydırıp iki parmakla büyüterek A'nın üstüne hizala.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
