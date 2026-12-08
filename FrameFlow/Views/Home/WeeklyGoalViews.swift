//
//  WeeklyGoalViews.swift
//  FrameFlow
//

import SwiftUI

/// Hedef halkası: Apple Fitness halkalarına benzer, doluluk = yapılan gün / hedef.
struct GoalRing: View {
    let done: Int
    let goal: Int
    var lineWidth: CGFloat = 10

    private var progress: Double { goal > 0 ? min(Double(done) / Double(goal), 1) : 0 }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.accentColor.opacity(0.18), lineWidth: lineWidth)
            Circle()
                // `trim`: şeklin yalnızca bir bölümünü çizer (0 = boş, 1 = tam daire).
                .trim(from: 0, to: progress)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                // Çizim saat 3 yönünden başlar; -90° ile tepeden başlatıyoruz.
                .rotationEffect(.degrees(-90))
            Text(verbatim: "\(done)/\(goal)")
                .font(.system(.title3, weight: .bold))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
        }
        .animation(.smooth, value: progress)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Haftalık hedef: \(goal) günün \(done) günü"))
    }
}

/// Ana Sayfa'daki "Haftalık hedef" kartı. Dokununca hedef seçimi açılır.
struct WeeklyGoalCard: View {
    let summary: HomeSummary
    let goal: Int
    let onEditGoal: () -> Void

    private var remaining: Int { max(goal - summary.weekDayCount, 0) }

    var body: some View {
        Button(action: onEditGoal) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Haftalık hedef")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("Haftada \(goal) gün")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.tint)
                }

                HStack(spacing: 16) {
                    GoalRing(done: summary.weekDayCount, goal: goal)
                        .frame(width: 76, height: 76)

                    VStack(alignment: .leading, spacing: 3) {
                        title
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.primary)
                        Text(verbatim: "\(String(localized: "\(summary.weekEntryCount) deneme")) · \(String(localized: "\(summary.weekSkillCount) hareket"))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }

                WeekDayDots(summary: summary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .glassCard()
    }

    /// Üç durum; üçlü operatörde düz metin çeviriyi kaybettireceği için ayrı `Text`'ler.
    @ViewBuilder
    private var title: some View {
        if remaining == 0 {
            Text("Hedef tamam!")
        } else if summary.weekDayCount == 0 {
            Text("Haftaya başlayalım")
        } else {
            Text("Hedefe \(remaining) gün kaldı")
        }
    }
}

/// Haftanın yedi günü: pratik yapılan günler dolu, bugün kesikli çerçeveli.
struct WeekDayDots: View {
    let summary: HomeSummary
    var size: CGFloat = 28

    @Environment(\.calendar) private var calendar

    var body: some View {
        HStack {
            ForEach(0..<7, id: \.self) { index in
                let date = calendar.date(byAdding: .day, value: index, to: summary.weekStart) ?? summary.weekStart
                let isToday = index == summary.todayIndex
                VStack(spacing: 5) {
                    dot(done: summary.weekPracticeDays.contains(index), isToday: isToday)
                    // "Pt", "Sa"... takvimin diline göre kendiliğinden çevrilir.
                    Text(date, format: .dateTime.weekday(.short))
                        .font(.caption2.weight(isToday ? .bold : .medium))
                        .foregroundStyle(isToday ? .primary : .tertiary)
                }
                if index < 6 { Spacer(minLength: 0) }
            }
        }
        .accessibilityHidden(true)   // Halkanın etiketi aynı bilgiyi zaten veriyor.
    }

    @ViewBuilder
    private func dot(done: Bool, isToday: Bool) -> some View {
        if done {
            Circle()
                .fill(Color.accentColor)
                .frame(width: size, height: size)
                .overlay {
                    Image(systemName: "checkmark")
                        .font(.system(size: size * 0.42, weight: .bold))
                        .foregroundStyle(.white)
                }
        } else if isToday {
            Circle()
                .strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
                .frame(width: size, height: size)
        } else {
            Circle()
                .fill(Color(.tertiarySystemFill))
                .frame(width: size, height: size)
        }
    }
}

/// Hedef seçimi: haftada 1–7 gün. Değişiklik anında kaydedilir (`@AppStorage`).
struct WeeklyGoalSheet: View {
    let daysDone: Int

    @AppStorage(WeeklyGoal.storageKey) private var goal = WeeklyGoal.defaultDays
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                GoalRing(done: daysDone, goal: goal, lineWidth: 14)
                    .frame(width: 116, height: 116)

                VStack(spacing: 6) {
                    Text("Haftada \(goal) gün")
                        .font(.title2.weight(.bold))
                    Text("Pratik yaptığın her gün sayılır; aynı gün kaç deneme eklediğin fark etmez.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 6) {
                    ForEach(Array(WeeklyGoal.range), id: \.self) { days in
                        dayButton(days)
                    }
                }

                Text("Önerilen: 3 gün. Dinlenme günleri de gelişimin parçası.")
                    .font(.footnote)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(.top, 8)
            .navigationTitle("Haftalık hedef")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Bitti") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
        .sensoryFeedback(.selection, trigger: goal)
    }

    private func dayButton(_ days: Int) -> some View {
        let isSelected = days == goal
        return Button {
            goal = days
        } label: {
            Text(days, format: .number)
                .font(.title3.weight(.bold))
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .background(
                    isSelected ? Color.accentColor : Color(.tertiarySystemFill),
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("Haftada \(days) gün"))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
