import SwiftData

extension ModelContext {
    /// Bekleyen değişiklikleri hemen diske yazar.
    ///
    /// SwiftData'nın autosave'i değişiklikleri "uygun bir anda" yazar; kullanıcı kaydettikten
    /// hemen sonra uygulamayı kapatırsa o an hiç gelmeyebilir ve kayıt kaybolur. Bu yüzden
    /// kullanıcının "Kaydet" dediği her yerde açıkça kaydediyoruz.
    /// Kayıt başarısız olursa değişiklikler geri alınır (`rollback`), böylece ekranda
    /// diske yazılmamış bir kayıt görünmez.
    /// - Returns: Kayıt başarılıysa `true`.
    @discardableResult
    func saveNow(_ what: String) -> Bool {
        do {
            try save()
            return true
        } catch {
            rollback()
            print("\(what) kaydedilemedi: \(error)")
            return false
        }
    }
}
