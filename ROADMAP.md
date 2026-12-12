# FlowSide – Yol Haritası

Hedef: Önce **ana iskelet** (2 ana iş: deneme ekle, karşılaştır). Her adım tek başına derlenebilir ve commit'lenebilir olmalı.

Sekmeler: **Ana Sayfa · Branşlarım · Ayarlar**
Akış: **Branşlarım → Hareketler → Hareket detayı → (Yeni deneme | Karşılaştır)**

---

## Faz 0 – Hazırlık
- [x] 0.1 Sürüm kararı: iOS 17.0 + Swift 6 dil modu
- [x] 0.2 Şablon dosyalarını temizle (`Item.swift`), klasör yapısını kur: `Models/`, `Services/`, `ViewModels/`, `Views/`
- [x] 0.3 Proje kurallarını içeren `CLAUDE.md` dosyası
- [x] 0.4 `git init` + `.gitignore` (ilk commit onayla)

## Faz 1 – Veri katmanı
- [x] 1.1 `SkillStatus` enum + `Skill` modeli
- [x] 1.2 `PracticeEntry` modeli (tarih, puan, not, video adı, süre, anahtar an, kırpma başlangıç/bitiş, küçük resim adı)
- [x] 1.3 `ModelContainer` kurulumu + Preview için örnek veri
- [x] 1.4 `VideoStorageService`: kopyala, sil, URL oluştur, küçük resim üret

## Faz 2 – Branşlar ve hareketler
- [x] 2.1 Hareket listesi + boş durum ekranı
- [x] 2.2 Hareket ekle / düzenle formu (ad, seviye, hedef notu)
- [x] 2.3 "Yoga pozlarıyla başla" hazır paketi
- [x] 2.4 Hareket silme (denemeler + diskteki videolar da silinir)
- [x] 2.5 "Branşlarım" ana sayfası: birden fazla branş, hazır branşlar, yeniden adlandırma ve silme

## Faz 3 – Ekran 2: Hareket detayı ve yeni deneme
- [x] 3.1 Deneme listesi (küçük resim, tarih, puan)
- [x] 3.2 Galeriden video seçme (`PhotosPicker`) ve `Documents/Videos/` içine kopyalama
- [x] 3.3 "Pozun anını seç" ekranı: oynatıcı, zaman çubuğu, "Bu an" düğmesi, isteğe bağlı kırpma
- [x] 3.4 Puan + not formu, kaydet
- [x] 3.5 Deneme silme (video dosyası da silinir)
- [x] 3.6 Denemeye dokununca düzenleme (an, aralık, puan, not)

## Faz 4 – Ekran 3: Karşılaştırma (çekirdek)
- [x] 4.1 `VideoComparisonManager`: iki oynatıcı, senkron oynat/durdur
- [x] 4.2 Anahtar ana göre hizalama + kırpılan aralıkta otomatik döngü
- [x] 4.3 Hız (1x / 0.5x / 0.25x), kare kare ilerleme, zaman çubuğu
- [x] 4.4 Bölünmüş görünüm (dikey videolar yan yana, yatay videolar alt alta)
- [x] 4.5 Hayalet görünüm: saydamlık, sürükle, büyüt, sıfırla
- [x] 4.6 Deneme çifti seçimi (varsayılan: ilk ve son)

## Faz 5 – Cila
- [x] 5.1 Koyu / açık mod kontrolü (video kutusu kenarları, hız düğmesi, işaret süreleri kontrastı), Türkçe tarih biçimleri
- [x] 5.3 PhotosPicker `preferredItemEncoding: .current`: gerçek cihazda içe aktarmada gereksiz dönüştürme yok
- [x] 5.2 Gerçek cihazda uçtan uca test
- [x] 5.4 Galeri gizlilik notu (PhotosPicker neden izin istemiyor)

## Faz 6 – Uygulama kabuğu, içerik ve dil
- [x] 6.1 Alt sekme çubuğu: Ana Sayfa · Branşlarım · Ayarlar
- [x] 6.2 Ayarlar: görünüm (Sistem/Açık/Koyu), depolama kullanımı, gizlilik, sürüm
- [x] 6.3 Ana Sayfa: kaldığın yerden devam, bu hafta, son gelişimin, ilk kullanım karşılaması
- [x] 6.4 Hazır içerik: 8 branş, 80 hareket (TR + EN), dil değişince çevrilen adlar, eski kayıtların taşınması
- [x] 6.5 TR / EN dil desteği: 130 arayüz metni (String Catalog, İngilizce tekil/çoğul), Ayarlar'da uygulama içi dil seçici (Sistem / Türkçe / English)


## Faz 7 – Tasarım kimliği
- [x] 7.1 Ana renk: indigo (açık / koyu mod için ayrı tonlar), normal SF Pro yazı tipi
- [x] 7.2 Her hazır branşa kendi rengi (ikon kutuları, başlanmamış hareket ikonları)
- [x] 7.3 Hareket listesi: "Çalıştıkların" / "Henüz başlamadıkların" bölümleri, renkli seviye etiketleri
- [x] 7.4 Titreşim geri bildirimi: pozun anı, başlangıç/bitiş, kare adımı, hız, puan
- [x] 7.5 Deneme satırlarında saat (aynı gün eklenen denemeler ayırt edilsin)
- [x] 7.8 Ana Sayfa: üst %30'da hareketli renk gradyanı (Hareketi Azalt'ta durur)
- [x] 7.9 Ana Sayfa: Liquid Glass kartlar ve düğmeler (iOS 26+ `.glassEffect`, iOS 17–25 buzlu cam)
- [x] 7.6 Branşlarım kart düzeni: büyük cam kartlar (branş rengi, son 4 denemenin küçük resmi), gradyansız arka plan, basılı tutunca yeniden adlandır / sil
- [x] 7.7 Uygulama ikonu: F | ꟻ (F ve ayna görüntüsü, indigo), açık / koyu / renklendirilmiş

## Faz 8 – Motivasyon
- [x] 8.1 Haftalık hedef: haftada kaç gün (varsayılan 3), Ana Sayfa'da halka + haftanın günleri, dokununca hedef seçimi
- [x] 8.2 "Bir ay önceki sen": yaklaşık bir ay önceki deneme ile en yenisi, dokununca tam o çift karşılaştırılır
- [x] 8.3 Seviye atlama kutlaması: hareket "Ustalaşıldı"ya geçince konfeti + ilk ve son deneme

## Faz 9 – App Store'a hazırlık (1.0)
- [x] 9.1 Gizlilik manifesti (`PrivacyInfo.xcprivacy`): veri toplanmıyor, izleme yok, `UserDefaults` gerekçesi
- [x] 9.2 Şifreleme beyanı (`ITSAppUsesNonExemptEncryption = NO`)
- [x] 9.3 İlk sürüm yalnızca iPhone ve yalnızca dikey ekran
- [x] 9.4a Apple Developer Program üyeliği (onaylandı)
- [x] 9.4b Ad değişikliği: "FrameFlow" mağazada dolu olduğu için **FlowSide** (Bundle ID `com.ZeynepSena.FlowSide`)
- [ ] 9.4c App Store Connect'te uygulama kaydı (TR: "FlowSide: Video Karşılaştır", EN: "FlowSide: Video Compare")
- [ ] 9.5 Gizlilik politikası sayfası (GitHub Pages)
- [ ] 9.6 Mağaza metinleri (TR + EN): ad, alt başlık, açıklama, anahtar kelimeler
- [ ] 9.7 Ekran görüntüleri (6.9 inç iPhone, gerçek yoga videolarıyla)
- [ ] 9.8 Arşiv → TestFlight'ta temiz kurulum testi → incelemeye gönder

---

## Sonraya (aklımızda dursun, ihtiyaç olursa)
- Sol/sağ taraf ve kamera açısı etiketleri
- Tutma süresi
- Referans video / "en iyi denemem" sabitleme
- Hayalet modunda renk tonu ve difference modu
- Karşılaştırmayı video olarak dışa aktarma
- Donmuş karede açı ölçer
- Vision ile vücut iskeleti
- Uygulama içi kamera (onion skin + geri sayım)
- Swift Charts ile ilerleme ekranı
- Live Activities
- 4. sekme: İlerleme (grafikler)
- iCloud eşitleme (SwiftData + CloudKit, giriş ekranı yok); önce ilişki dizileri isteğe bağlı yapılmalı (`[Skill]?`), yayından sonra olduğu için `VersionedSchema` ile geçiş gerekir. Videolar iCloud Drive'da ayrıca taşınır.
- iPad desteği ve yatay ekran
