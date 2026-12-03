//
//  RootTabView.swift
//  FrameFlow
//

import SwiftUI
import SwiftData

/// Uygulamanın sekmeleri.
enum AppTab: Hashable {
    case home
    case disciplines
    case settings
}

/// Uygulamanın kökü: alt sekme çubuğu.
///
/// Her sekmenin kendi `NavigationStack`'i var. Böylece bir sekmede derine inip
/// başka sekmeye geçtiğinde, geri döndüğünde kaldığın sayfa korunur.
struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab: AppTab = .home

    /// `@AppStorage`: küçük bir tercihi `UserDefaults`'ta saklar ve değişince
    /// bu view'ı kendiliğinden yeniden çizer. Ayarlar ekranı aynı anahtara yazıyor.
    @AppStorage(AppAppearance.storageKey) private var appearance: AppAppearance = .system

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(selectedTab: $selectedTab)
                .tabItem { Label("Ana Sayfa", systemImage: "house") }
                .tag(AppTab.home)

            DisciplineListView()
                .tabItem { Label("Branşlarım", systemImage: "square.grid.2x2") }
                .tag(AppTab.disciplines)

            SettingsView()
                .tabItem { Label("Ayarlar", systemImage: "gearshape") }
                .tag(AppTab.settings)
        }
        // `nil` = sistemi takip et.
        .preferredColorScheme(appearance.colorScheme)
        // Eski kayıtları hazır içerik kataloğuyla eşleştir (zaten eşleşmişse hiçbir şey yapmaz).
        .task { PresetMigration.run(in: modelContext) }
    }
}

#Preview {
    RootTabView()
        .modelContainer(SampleData.container)
}
