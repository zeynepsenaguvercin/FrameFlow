//
//  PresetMigration.swift
//  FrameFlow
//

import Foundation
import SwiftData

/// Hazır içerik anahtarları (`presetKey`) gelmeden önce kaydedilmiş branş ve hareketleri
/// katalogla eşleştirir.
///
/// Eskiden hazır bir hareket "Aşağı Bakan Köpek" adıyla düz metin olarak saklanıyordu.
/// Bu kayıtlar dil değişince çevrilemez. Uygulama her açıldığında anahtarı olmayan kayıtların
/// adı katalogdaki bir adla (TR ya da EN) birebir eşleşiyorsa anahtarı ekleriz ve adı boşaltırız.
/// İş bir kez yapılınca sonraki açılışlarda eşleşecek kayıt kalmaz; yani tekrar çalışması zararsız
/// (idempotent).
enum PresetMigration {
    static func run(in context: ModelContext) {
        guard let disciplines = try? context.fetch(FetchDescriptor<Discipline>()) else { return }
        var didChange = false

        // 1) Branşlar
        for discipline in disciplines where discipline.presetKey == nil {
            guard let preset = PresetCatalog.disciplines.first(where: { $0.name.matches(discipline.name) }) else { continue }
            discipline.presetKey = preset.key
            discipline.name = ""
            didChange = true
        }

        // 2) Hazır branşlardaki hareketler
        for discipline in disciplines {
            guard let preset = discipline.preset else { continue }
            for skill in discipline.skills where skill.presetKey == nil {
                guard let move = preset.moves.first(where: { $0.name.matches(skill.name) }) else { continue }
                skill.presetKey = move.key
                skill.name = ""
                // Not, hazır notun aynısıysa o da çevrilsin; kullanıcı değiştirdiyse dokunma.
                if move.note.matches(skill.targetNote) {
                    skill.targetNote = ""
                }
                didChange = true
            }
        }

        if didChange {
            try? context.save()
        }
    }
}
