//
//  HomeView.swift
//  FrameFlow
//

import PhotosUI
import SwiftUI
import SwiftData

/// Ana Sayfa sekmesi: "Bugün ne yapacağım?"
struct HomeView: View {
    @Binding var selectedTab: AppTab

    /// En yeni deneme en başta.
    @Query(sort: \PracticeEntry.date, order: .reverse) private var entries: [PracticeEntry]
    @Query private var disciplines: [Discipline]
    @State private var viewModel = HomeViewModel()
    @AppStorage(WeeklyGoal.storageKey) private var weeklyGoal = WeeklyGoal.defaultDays
    @State private var isEditingGoal = false

    private var summary: HomeSummary { HomeSummary(entries: entries) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    content
                }
                .padding()
            }
            // Kaydırırken üst ve alt kenarda kademeli bulanıklık (native progressive blur).
            .progressiveEdgeBlur()
            // Gradyan kaydırılan içeriğin ARKASINDA sabit duruyor: kartlar üstünden
            // geçerken cam yüzeylerden süzülerek görünüyor.
            .background {
                GeometryReader { proxy in
                    AnimatedGradientHeader()
                        .frame(height: proxy.size.height * 0.3)
                        .frame(maxHeight: .infinity, alignment: .top)
                }
                .background(Color(.systemGroupedBackground))
                .ignoresSafeArea()
            }
            .navigationTitle(viewModel.greeting())
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .skill(let skill): SkillDetailView(skill: skill)
                case .compare(let skill): ComparisonView(skill: skill)
                case .comparePair(let skill, let from, let to): ComparisonView(skill: skill, from: from, to: to)
                }
            }
            .onChange(of: viewModel.pickerItem) {
                viewModel.handlePickedItem(for: summary.lastSkill)
            }
            .sheet(item: $viewModel.editorRequest) { request in
                EntryEditorView(request: request)
            }
            .sheet(isPresented: $isEditingGoal) {
                WeeklyGoalSheet(daysDone: summary.weekDayCount)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        let summary = summary
        if disciplines.isEmpty {
            HomeMessageCard(
                systemImage: "figure.yoga",
                title: "FrameFlow'a hoş geldin",
                message: "Bir branş seç, hareketlerini ekle ve denemelerini yan yana kıyasla.",
                buttonTitle: "Branş seç"
            ) { selectedTab = .disciplines }
        } else if let skill = summary.lastSkill {
            continueCard(skill: skill, lastDate: summary.lastPracticeDate)
            WeeklyGoalCard(summary: summary, goal: weeklyGoal) { isEditingGoal = true }
            // Önce "bir ay önceki sen"; henüz bir aylık geçmiş yoksa ilk ve son deneme.
            if let moment = summary.pastMoment {
                PastMomentCard(moment: moment)
            } else if let progressSkill = summary.progressSkill {
                ProgressCard(skill: progressSkill)
            }
        } else {
            HomeMessageCard(
                systemImage: "video.badge.plus",
                title: "İlk denemeni ekle",
                message: "Branşlarım'dan bir hareket seç ve ilk antrenman videonu yükle.",
                buttonTitle: "Branşlarıma git"
            ) { selectedTab = .disciplines }
        }
    }

    // MARK: - Kaldığın yerden devam

    private func continueCard(skill: Skill, lastDate: Date?) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeader(title: "Kaldığın yerden devam")

            NavigationLink(value: HomeRoute.skill(skill)) {
                HStack(spacing: 12) {
                    ThumbnailView(fileName: skill.sortedEntries.last?.thumbnailFileName)
                        .frame(width: 64, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(skill.displayName)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.primary)
                        Text(subtitle(for: skill, lastDate: lastDate))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.tertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            AdaptiveButtonRow(spacing: 10) {
                PhotosPicker(
                    selection: $viewModel.pickerItem,
                    matching: .videos,
                    preferredItemEncoding: .current
                ) {
                    Label("Yeni deneme", systemImage: "video.badge.plus")
                        .frame(maxWidth: .infinity)
                }
                .glassButton(prominent: true)

                if skill.entries.count >= 2 {
                    NavigationLink(value: HomeRoute.compare(skill)) {
                        Label("Karşılaştır", systemImage: "square.split.2x1")
                            .frame(maxWidth: .infinity)
                    }
                    .glassButton(prominent: false)
                }
            }
            .font(.subheadline.weight(.semibold))
            .controlSize(.large)
        }
        .homeCard()
    }

    private func subtitle(for skill: Skill, lastDate: Date?) -> String {
        let discipline = skill.discipline?.displayName ?? ""
        guard let lastDate else { return discipline }
        let relative = lastDate.formatted(.relative(presentation: .named, unitsStyle: .abbreviated))
        return discipline.isEmpty ? relative : "\(discipline) · \(relative)"
    }
}

// MARK: - Son gelişimin

/// En son çalışılan hareketin ilk ve son denemesi yan yana; dokununca karşılaştırma açılır.
private struct ProgressCard: View {
    let skill: Skill

    var body: some View {
        let entries = skill.sortedEntries
        NavigationLink(value: HomeRoute.compare(skill)) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    CardHeader(title: "Son gelişimin")
                    Spacer()
                    Text(skill.displayName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 10) {
                    if let first = entries.first, let last = entries.last {
                        frame(entry: first, label: String(localized: "İlk"))
                        Image(systemName: "arrow.right")
                            .foregroundStyle(.secondary)
                        frame(entry: last, label: String(localized: "Son"))
                    }
                }
            }
            .homeCard()
        }
        .buttonStyle(.plain)
    }

    private func frame(entry: PracticeEntry, label: String) -> some View {
        VStack(spacing: 6) {
            ThumbnailView(fileName: entry.thumbnailFileName)
                .frame(maxWidth: .infinity)
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            Text(verbatim: "\(label) · \(entry.date.formatted(.dateTime.day().month(.abbreviated)))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Bir ay önceki sen

/// Yaklaşık bir ay önceki deneme ile en yenisi yan yana; dokununca tam bu çift karşılaştırılır.
private struct PastMomentCard: View {
    let moment: ProgressMoment

    var body: some View {
        NavigationLink(value: HomeRoute.comparePair(moment.skill, from: moment.then, to: moment.latest)) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    // Bir aydan çok daha eskiyse "bir ay" demek yanlış olur.
                    if moment.dayGap <= 45 {
                        CardHeader(title: "Bir ay önceki sen")
                    } else {
                        CardHeader(title: "Geçmişteki sen")
                    }
                    Spacer()
                    Text(moment.skill.displayName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                HStack(spacing: 10) {
                    MomentFrame(entry: moment.then, label: moment.then.date.formatted(.dateTime.day().month(.abbreviated)))
                    Image(systemName: "arrow.right")
                        .foregroundStyle(.secondary)
                    MomentFrame(entry: moment.latest, label: latestLabel)
                }

                Text("\(moment.dayGap) gün, \(moment.entryCount) deneme. Yan yana bak, farkı gör.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .homeCard()
        }
        .buttonStyle(.plain)
    }

    /// En yeni deneme bugünse "Bugün", değilse tarihi.
    private var latestLabel: String {
        Calendar.current.isDateInToday(moment.latest.date)
            ? String(localized: "Bugün")
            : moment.latest.date.formatted(.dateTime.day().month(.abbreviated))
    }
}

/// Karttaki büyük küçük resim + altındaki tarih etiketi.
private struct MomentFrame: View {
    let entry: PracticeEntry
    let label: String

    var body: some View {
        VStack(spacing: 6) {
            ThumbnailView(fileName: entry.thumbnailFileName)
                .frame(maxWidth: .infinity)
                .frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            Text(verbatim: label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Küçük bileşenler

private struct CardHeader: View {
    /// `LocalizedStringKey`: çağıran yer düz metin yazınca SwiftUI onu çeviri anahtarı olarak kullanır.
    let title: LocalizedStringKey

    var body: some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.secondary)
    }
}

/// İlk kullanım / boş durum kartı.
private struct HomeMessageCard: View {
    let systemImage: String
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let buttonTitle: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(size: 44))
                .foregroundStyle(.tint)
            Text(title)
                .font(.title3.weight(.semibold))
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button(buttonTitle, action: action)
                .glassButton(prominent: true)
                .controlSize(.large)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .homeCard()
    }
}

private extension View {
    /// Ana sayfa kartlarının ortak görünümü: Liquid Glass (eski iOS'ta buzlu cam).
    func homeCard() -> some View {
        padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard()
    }
}

#Preview("Örnek veri") {
    HomeView(selectedTab: .constant(.home))
        .modelContainer(SampleData.container)
}

#Preview("Boş") {
    HomeView(selectedTab: .constant(.home))
        .modelContainer(for: [Discipline.self, Skill.self, PracticeEntry.self], inMemory: true)
}
