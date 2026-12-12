//
//  DisciplineListViewModel.swift
//  FrameFlow
//

import SwiftUI
import SwiftData

/// "Branş ekle" ekranındaki seçim: hazır bir branş ya da kullanıcının yazdığı bir ad.
enum DisciplineChoice {
    case preset(DisciplinePreset)
    case custom(String)
}

/// Bir branş kartında gösterilenler. Yeni veri saklamaz; hepsi mevcut hareket ve
/// denemelerden hesaplanır (Ana Sayfa'daki `HomeSummary` ile aynı yaklaşım).
struct DisciplineCardSummary {
    /// Kartta en fazla kaç küçük resim gösterilir; fazlası "+N" kutusunda toplanır.
    static let thumbnailLimit = 4

    let moveCount: Int
    /// En az bir denemesi olan hareket sayısı.
    let startedCount: Int
    let entryCount: Int
    /// En yeniden eskiye, en fazla `thumbnailLimit` deneme.
    let recentEntries: [PracticeEntry]
    let lastPracticeDate: Date?

    init(discipline: Discipline) {
        let skills = discipline.skills
        let entries = skills.flatMap(\.entries).sorted { $0.date > $1.date }
        moveCount = skills.count
        startedCount = skills.filter { !$0.entries.isEmpty }.count
        entryCount = entries.count
        recentEntries = Array(entries.prefix(Self.thumbnailLimit))
        lastPracticeDate = entries.first?.date
    }

    /// Küçük resimlere sığmayan deneme sayısı ("+5").
    var hiddenEntryCount: Int { max(0, entryCount - recentEntries.count) }

    /// "15 hareket · 4 çalışılıyor" / "10 hareket" / "Henüz hareket yok"
    var subtitle: String {
        guard moveCount > 0 else { return String(localized: "Henüz hareket yok") }
        let moves = String(localized: "\(moveCount) hareket")
        guard startedCount > 0 else { return moves }
        return "\(moves) · \(String(localized: "\(startedCount) çalışılıyor"))"
    }

    /// "2 gün önce": kısaltılmış birimler sağ üst köşeye sığsın diye.
    var lastPracticeText: String? {
        lastPracticeDate?.formatted(.relative(presentation: .named, unitsStyle: .abbreviated))
    }
}

/// "Branşlarım" ana sayfasının mantığı ve ekran durumu.
@Observable
final class DisciplineListViewModel {
    /// Gezinme yığını. Yeni branş eklenince doğrudan o branşın sayfasına geçmek için.
    var path = NavigationPath()

    var isAddingDiscipline = false

    var disciplinePendingDeletion: Discipline?
    var isConfirmingDeletion: Bool {
        get { disciplinePendingDeletion != nil }
        set { if !newValue { disciplinePendingDeletion = nil } }
    }

    var disciplineBeingRenamed: Discipline?
    var renameText = ""
    var isRenaming: Bool {
        get { disciplineBeingRenamed != nil }
        set { if !newValue { disciplineBeingRenamed = nil } }
    }

    private let storage: VideoStorageService

    init(storage: VideoStorageService = .shared) {
        self.storage = storage
    }

    // MARK: - Ekleme

    /// Seçilen branşı ekler ve sayfasını açar. Zaten varsa onu açar.
    func add(_ choice: DisciplineChoice, existing disciplines: [Discipline], into context: ModelContext) {
        let discipline: Discipline
        switch choice {
        case .preset(let preset):
            if let existing = disciplines.first(where: { $0.presetKey == preset.key }) {
                path.append(existing)
                return
            }
            // Ad boş: o anki dilde katalogdan gelecek.
            discipline = Discipline(name: "", symbolName: preset.symbolName, presetKey: preset.key)

        case .custom(let name):
            if let existing = disciplines.first(where: { $0.displayName.caseInsensitiveCompare(name) == .orderedSame }) {
                path.append(existing)
                return
            }
            discipline = Discipline(name: name, symbolName: DisciplinePreset.customSymbolName)
        }
        context.insert(discipline)
        guard context.saveNow("Branş") else { return }
        path.append(discipline)
    }

    // MARK: - Yeniden adlandırma

    func startRenaming(_ discipline: Discipline) {
        renameText = discipline.displayName
        disciplineBeingRenamed = discipline
    }

    func commitRename() {
        let trimmed = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
        if let discipline = disciplineBeingRenamed, !trimmed.isEmpty {
            // Hazır adla aynıysa boş bırak: dil değişince çevirisi gelmeye devam etsin.
            discipline.name = discipline.preset?.name.matches(trimmed) == true ? "" : trimmed
            // Model kendi context'ini bilir; ViewModel'e ayrıca context taşımaya gerek yok.
            discipline.modelContext?.saveNow("Branş adı")
        }
        disciplineBeingRenamed = nil
    }

    // MARK: - Silme

    /// Branşı, tüm hareketlerini, denemelerini ve videolarını siler.
    func delete(_ discipline: Discipline, from context: ModelContext) {
        let files = discipline.storedFiles   // 1) Dosya adlarını önce topla.
        context.delete(discipline)           // 2) Zincirleme cascade ile hepsini sil.
        do {
            try context.save()
        } catch {
            context.rollback()
            print("Branş silinemedi: \(error)")
            return
        }
        storage.deleteFiles(files)           // 3) Kayıt başarılıysa diski temizle.
    }

    /// Branşın kendi sayfasından silme: önce listeye geri dön, sonra sil.
    ///
    /// Neden beklemeli? Sayfa kapanma animasyonu sürerken o sayfa hâlâ branşın adını
    /// okuyor. Kaydı o an silersek ekran silinmiş bir nesneye erişir. Animasyon bitince
    /// silmek hem güvenli hem de kartın listeden kayboluşu görünür oluyor.
    func deleteAfterLeavingPage(_ discipline: Discipline, from context: ModelContext) {
        if !path.isEmpty { path.removeLast() }
        Task {
            try? await Task.sleep(for: .milliseconds(450))
            withAnimation { delete(discipline, from: context) }
        }
    }

    // MARK: - Görünüm metinleri

    /// Ekrandaki sıra: en son çalışılan branş en üstte. Hiç denemesi olmayanlar
    /// en altta, kendi aralarında eklenme sırasıyla.
    func ordered(_ disciplines: [Discipline]) -> [Discipline] {
        disciplines.sorted { lhs, rhs in
            switch (lhs.lastPracticeDate, rhs.lastPracticeDate) {
            case let (l?, r?): l > r
            case (_?, nil): true
            case (nil, _?): false
            case (nil, nil): lhs.createdAt < rhs.createdAt
            }
        }
    }

    func summary(for discipline: Discipline) -> DisciplineCardSummary {
        DisciplineCardSummary(discipline: discipline)
    }

    /// Onay penceresindeki açıklama. `static`: branş sayfası da aynı metni kullanıyor.
    static func deletionMessage(for discipline: Discipline) -> String {
        let count = discipline.skills.count
        guard count > 0 else { return String(localized: "\"\(discipline.displayName)\" silinecek.") }
        return String(localized: "\"\(discipline.displayName)\" ve içindeki \(count) hareket, tüm denemeleri ve videolarıyla birlikte kalıcı olarak silinecek.")
    }
}
