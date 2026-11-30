//
//  SampleData.swift
//  FrameFlow
//

#if DEBUG
import Foundation
import SwiftData

/// Xcode Preview'ları için sadece bellekte yaşayan örnek veritabanı.
/// `#if DEBUG` sayesinde App Store derlemesine girmez.
@MainActor
enum SampleData {
    static let container: ModelContainer = {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        do {
            let container = try ModelContainer(
                for: Skill.self, PracticeEntry.self,
                configurations: configuration
            )
            insertSamples(into: container.mainContext)
            return container
        } catch {
            fatalError("Örnek ModelContainer oluşturulamadı: \(error)")
        }
    }()

    private static func insertSamples(into context: ModelContext) {
        let downwardDog = Skill(
            name: "Aşağı Bakan Köpek",
            category: "Yoga",
            status: .improving,
            targetNote: "Topuklar yere değsin, sırt düz kalsın."
        )
        let crow = Skill(name: "Karga Duruşu", category: "Yoga", status: .learning)
        let warrior = Skill(name: "Savaşçı II", category: "Yoga", status: .mastered)

        [downwardDog, crow, warrior].forEach(context.insert)

        let calendar = Calendar.current
        downwardDog.entries.append(contentsOf: [
            PracticeEntry(
                date: calendar.date(byAdding: .day, value: -30, to: .now) ?? .now,
                rating: 2,
                note: "Topuklar havada kaldı.",
                videoFileName: "sample-1.mov",
                duration: 14
            ),
            PracticeEntry(
                date: .now,
                rating: 4,
                note: "Sırt daha düz.",
                videoFileName: "sample-2.mov",
                duration: 12,
                keyMomentSeconds: 5
            ),
        ])
    }
}
#endif
