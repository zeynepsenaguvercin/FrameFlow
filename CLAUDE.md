# FlowSide – Proje Kuralları

FlowSide, hareket çalışması yapanların (ilk hedef: **yoga**) antrenman videolarını hareket bazlı saklayıp iki denemeyi **Üst-alt (Split)** veya **Hayalet (Ghost overlay)** modunda senkron karşılaştırdığı bir iOS uygulamasıdır.

**Ad:** Kullanıcının gördüğü ad **FlowSide** (ana ekran adı `INFOPLIST_KEY_CFBundleDisplayName`, Bundle ID `com.ZeynepSena.FlowSide`). Xcode projesi, target, modül ve klasörler iç kod adı **FrameFlow** olarak kalır; yeniden adlandırma riskli ve kullanıcıya görünmez. Arayüz metinlerinde her zaman "FlowSide" yaz.

Yapılacaklar ve ertelenen özellikler: [ROADMAP.md](ROADMAP.md)

## Ürün ilkesi: sadelik
- Alt sekmeler: **Ana Sayfa** (kaldığın yerden devam, bu hafta, son gelişimin) · **Branşlarım** · **Ayarlar**. Her sekmenin kendi `NavigationStack`'i var.
- Gezinme: **Branşlarım** → **Hareketler** → **Hareket detayı** → **Karşılaştırma**. Kullanıcı birden fazla branşı (örn. Yoga + Buz pateni) birlikte çalışabilir.
- Ana sayfa yeni veri saklamaz; her şeyi mevcut denemelerden hesaplar (`HomeSummary`).
- **2 ana iş**: deneme ekle, karşılaştır.
- Ayar yerine **akıllı varsayılan** (örn. karşılaştırmada ilk ve son deneme otomatik seçili; kırpılan aralık otomatik döngü).
- ROADMAP'teki "Sonraya" listesinde olmayan bir özelliği kullanıcı istemeden ekleme.

## Teknik çerçeve
- iOS 17.0+, Swift 6 dil modu, %100 SwiftUI. Varsayılan actor izolasyonu `MainActor` (`SWIFT_DEFAULT_ACTOR_ISOLATION`); arka planda çalışması gereken işler açıkça `nonisolated` / ayrı actor olarak işaretlenir.
- iOS 17 dışı API kullanılırsa `if #available` ile korunur.
- View `init`'inde ağır nesne (AVPlayer, ağır ViewModel) oluşturma: SwiftUI `init`'i sık ve hatta ekran açılmadan çağırabilir. Bunları `onAppear`/`.task` içinde oluştur; `!` ile zorla açma kullanma.
- Diller: **Türkçe (kaynak) + İngilizce**. Desteklenmeyen telefon dillerinde uygulama **İngilizce** açılır: uygulama target'ında `DEVELOPMENT_LANGUAGE = en` (Info.plist'te `CFBundleDevelopmentRegion`). Proje seviyesindeki geliştirme dili `tr` kalır; String Catalog'un kaynak dili odur, değiştirme. Arayüz metinleri `FrameFlow/Localizable.xcstrings`'te (String Catalog); hazır branş/hareket içeriği `PresetCatalog`'ta (`LocalizedText`).
- Yeni metin yazarken: `Text("…")`, `Button("…")`, `Label("…", …)` gibi doğrudan yazılan metinler kendiliğinden çevrilir. `String` döndüren yerlerde (ViewModel, enum `title`, hesaplanan özellik) `String(localized: "…")` kullan. Üçlü operatörde iki düz metin (`a ? "x" : "y"`) çeviriyi kaybettirir → `a ? Text("x") : Text("y")`. Yardımcı view parametreleri metin alıyorsa tipi `LocalizedStringKey` olsun. Sayılı ifadelerde İngilizce tekil/çoğul varyasyonu ekle. Yeni anahtarın İngilizcesini catalog'a yazmadan iş bitmiş sayılmaz.
- Mimari: MVVM + `@Observable`. View dosyaları sadece UI ve etkileşim içerir; medya senkronizasyonu ve dosya işleri `Services/` veya `ViewModels/` katmanındadır.
- Klasörler: `FrameFlow/Models/`, `FrameFlow/Services/`, `FrameFlow/ViewModels/`, `FrameFlow/Views/`
- Arayüz: Apple HIG, koyu/açık mod, SF Symbols, sade animasyonlar. Kaynak metinler Türkçe yazılır, İngilizcesi catalog'a eklenir.
- Görsel kimlik: ana renk **indigo** (`AccentColor` asset; kodda `.tint` / `Color.accentColor`, sabit `.blue` yazma), yazı tipi sistem SF Pro (yuvarlak değil). Branş renkleri `Discipline.tint` (`Views/Components/Discipline+UI.swift`), seviye renkleri `SkillStatus.tint` (turuncu / mavi / yeşil). Önemli dokunuşlarda `.sensoryFeedback` kullan.
- Cam yüzeyler: `View.glassCard()` / `View.glassButton(prominent:)` (`Views/Components/Glass.swift`); iOS 26+ `.glassEffect`, öncesinde `.ultraThinMaterial`. Sürüm kontrolünü ekranlara dağıtma, bu yardımcıları kullan. Hareketli başlık: `AnimatedGradientHeader` (şu an Ana Sayfa'da, ekranın üst %30'u).

## Veri katmanı (SwiftData)
- `Discipline` (branş): id, name, presetKey?, symbolName (SF Symbol), createdAt, `@Relationship(deleteRule: .cascade) var skills: [Skill]`
- `Skill`: id, name, presetKey?, statusRaw (`SkillStatus`: Öğreniliyor / Geliştiriliyor / Ustalaşıldı, kodda `status` ile), targetNote, createdAt, discipline: `Discipline?`, `@Relationship(deleteRule: .cascade) var entries: [PracticeEntry]`
- **Hazır içerik** `Models/PresetCatalog.swift`'te (veritabanı modeli değil): 8 branş ve hareketleri, her metin TR + EN (`LocalizedText`). Hazır kayıtta `presetKey` dolu ve `name`/`targetNote` **boş** tutulur; ekranda her zaman `displayName` / `displayTargetNote` kullanılır, böylece dil değişince çeviri gelir. Kullanıcı adı değiştirirse `name` dolar ve çevrilmez. `presetKey` değerleri kalıcıdır, asla değiştirilmez.
- `PresetMigration`: anahtarsız eski kayıtları açılışta katalogla eşleştirir (tekrar çalışması zararsız).
- Silme sırası: önce dosya adlarını topla (`storedFiles`) → veritabanından sil ve `save()` → başarılıysa diskteki dosyaları sil.
- `PracticeEntry`: id, date, rating (1–5), note, videoFileName, thumbnailFileName, duration, keyMomentSeconds?, trimStart?, trimEnd?, skill: `Skill?`

## Medya ve dosya katmanı
- Videolar `Documents/Videos/` içine kopyalanır. SwiftData'da **sadece dosya adı** saklanır, tam yol asla saklanmaz (uygulama container yolu güncellemelerde değişebilir). URL her seferinde `URL.documentsDirectory` üzerinden oluşturulur.
- `VideoStorageService`: kopyalama, silme, URL oluşturma, küçük resim üretimi. Bir entry (veya skill) silindiğinde diskteki video ve küçük resim de silinmelidir.
- `VideoComparisonManager` (`@Observable`): iki `AVPlayer`, senkron oynat/durdur, `rate` ile hız, `seek(to:toleranceBefore: .zero, toleranceAfter: .zero)` ile hassas senkron. Kare adımı **zaman bazlı** yapılır (iki video farklı fps olabilir). Hizalama `keyMomentSeconds` farkına göre yapılır.

## Derleme doğrulaması
Önemli her değişiklikten sonra:
```bash
xcodebuild -project FrameFlow.xcodeproj -scheme FrameFlow -destination 'generic/platform=iOS Simulator' build
```

## Git kuralı (ÇOK ÖNEMLİ)
- Kullanıcı açıkça onay vermeden `git commit` veya `git push` **çalıştırma**.
- Bir özellik/model/ekran tamamlanıp derleme hatasız geçtiğinde şunu sor: *"Bu aşama temiz şekilde tamamlandı, dilersen şu commit mesajıyla Git'e kaydedelim mi?"* ve önerdiğin commit mesajını sun.

## Eğitici mentorluk kuralı (ÇOK ÖNEMLİ)
- Kullanıcı bu projeyi iOS mimarisini öğrenerek inşa ediyor. İletişim dili **Türkçe**.
- Kodu yazıp geçme: her adımda kritik mimari kararları ve kullanılan önemli yapıları (`@Observable`, `@Relationship`, `AVPlayer` senkronizasyonu, `Documents` dizini yönetimi vb.) kısa, net ve eğitici şekilde açıkla.
- Yeni bir terimi ilk kullandığında ne olduğunu bir cümleyle tanımla.
