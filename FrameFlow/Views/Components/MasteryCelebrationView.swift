//
//  MasteryCelebrationView.swift
//  FrameFlow
//

import SwiftUI

/// Bir hareket "Ustalaşıldı"ya geçtiğinde: konfeti, ilk deneme ile en yenisi yan yana.
///
/// Kendi `NavigationStack`'i var: "Yan yana izle" karşılaştırmayı bu ekranın içinde açar,
/// böylece kutlamayı açan form ya da liste hiç etkilenmez.
struct MasteryCelebrationView: View {
    let skill: Skill

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    var body: some View {
        let entries = skill.sortedEntries
        NavigationStack {
            ZStack {
                if !reduceMotion {
                    ConfettiView()
                        .ignoresSafeArea()
                }
                card(first: entries.first, latest: entries.count >= 2 ? entries.last : nil, total: entries.count)
                    .padding(.horizontal, 16)
                    .scaleEffect(hasAppeared || reduceMotion ? 1 : 0.9)
                    .opacity(hasAppeared ? 1 : 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationDestination(for: Skill.self) { skill in
                ComparisonView(skill: skill)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        // Arkadaki ekran karartılmış olarak görünmeye devam etsin.
        .presentationBackground(.black.opacity(0.45))
        .sensoryFeedback(.success, trigger: hasAppeared)
        .onAppear {
            withAnimation(.spring(duration: 0.5, bounce: 0.35)) { hasAppeared = true }
        }
    }

    private func card(first: PracticeEntry?, latest: PracticeEntry?, total: Int) -> some View {
        VStack(spacing: 14) {
            Image(systemName: SkillStatus.mastered.systemImage)
                .font(.system(size: 30))
                .foregroundStyle(SkillStatus.mastered.tint)
                .frame(width: 64, height: 64)
                .background(SkillStatus.mastered.tint.opacity(0.16), in: Circle())

            Text(SkillStatus.mastered.title.uppercased())
                .font(.footnote.weight(.bold))
                .tracking(0.4)
                .foregroundStyle(SkillStatus.mastered.tint)

            Text(skill.displayName)
                .font(.title2.weight(.bold))
                .multilineTextAlignment(.center)

            if let first {
                Text("İlk denemen \(first.date.formatted(.relative(presentation: .named))). Toplam \(total) deneme.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                HStack(spacing: 8) {
                    frame(entry: first, label: String(localized: "İlk"))
                    if let latest {
                        frame(entry: latest, label: String(localized: "Son"))
                    }
                }
            }

            HStack(spacing: 10) {
                Button {
                    dismiss()
                } label: {
                    Text("Kapat").frame(maxWidth: .infinity)
                }
                .glassButton(prominent: false)
                if latest != nil {
                    NavigationLink(value: skill) {
                        Text("Yan yana izle").frame(maxWidth: .infinity)
                    }
                    .glassButton(prominent: true)
                }
            }
            .font(.subheadline.weight(.semibold))
            .controlSize(.large)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 32, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 30, y: 12)
    }

    private func frame(entry: PracticeEntry, label: String) -> some View {
        ThumbnailView(fileName: entry.thumbnailFileName)
            .frame(maxWidth: .infinity)
            .frame(height: 140)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(alignment: .bottomLeading) {
                Text(verbatim: "\(label) · \(entry.date.formatted(.dateTime.day().month(.abbreviated)))")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(.black.opacity(0.45), in: Capsule())
                    .padding(8)
            }
    }
}

/// Yukarıdan düşen renkli kâğıt parçaları. Tek seferlik; dokunuşları engellemez.
private struct ConfettiView: View {
    /// `@State`: parçalar ilk çizimde bir kez rastgele üretilir. Düz `let` olsaydı SwiftUI
    /// view'ı her yeniden oluşturduğunda konfeti baştan rastgele dizilip zıplardı.
    @State private var pieces = ConfettiPiece.make(count: 44)
    @State private var isFalling = false

    var body: some View {
        GeometryReader { proxy in
            ForEach(pieces) { piece in
                RoundedRectangle(cornerRadius: 2)
                    .fill(piece.color)
                    .frame(width: piece.width, height: piece.height)
                    .rotationEffect(.degrees(isFalling ? piece.spin : 0))
                    .position(
                        x: piece.x * proxy.size.width,
                        y: isFalling ? proxy.size.height + 40 : -40 - piece.lead
                    )
                    .animation(.easeIn(duration: piece.duration).delay(piece.delay), value: isFalling)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear { isFalling = true }
    }
}

private struct ConfettiPiece: Identifiable {
    let id = UUID()
    let x: CGFloat
    let lead: CGFloat
    let width: CGFloat
    let height: CGFloat
    let spin: Double
    let duration: Double
    let delay: Double
    let color: Color

    static func make(count: Int) -> [ConfettiPiece] {
        let colors: [Color] = [.accentColor, .purple, .teal, .orange, .pink, .yellow, .green]
        return (0..<count).map { _ in
            ConfettiPiece(
                x: .random(in: 0.02...0.98),
                lead: .random(in: 0...240),
                width: .random(in: 6...10),
                height: .random(in: 10...16),
                spin: .random(in: 180...720),
                duration: .random(in: 2.2...3.6),
                delay: .random(in: 0...0.4),
                color: colors.randomElement() ?? .accentColor
            )
        }
    }
}
