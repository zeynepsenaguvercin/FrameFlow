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
                for: Discipline.self, Skill.self, PracticeEntry.self,
                configurations: configuration
            )
            insertSamples(into: container.mainContext)
            return container
        } catch {
            fatalError("Örnek ModelContainer oluşturulamadı: \(error)")
        }
    }()

    /// Preview'larda kullanılacak örnek "Yoga" branşı.
    static var yoga: Discipline {
        let descriptor = FetchDescriptor<Discipline>(predicate: #Predicate { $0.presetKey == "yoga" })
        guard let yoga = try? container.mainContext.fetch(descriptor).first else {
            fatalError("Örnek Yoga branşı bulunamadı.")
        }
        return yoga
    }

    private static func insertSamples(into context: ModelContext) {
        // Hazır branş ve hareketlerde ad boş: o anki dilde katalogdan gelir.
        let yoga = Discipline(name: "", symbolName: "figure.yoga", presetKey: "yoga")
        let skating = Discipline(name: "", symbolName: "figure.ice.skating", presetKey: "iceSkating")
        context.insert(yoga)
        context.insert(skating)

        let downwardDog = Skill(
            name: "",
            presetKey: "yoga.downwardDog",
            status: .improving,
            targetNote: "Topuklar yere değsin, sırt düz kalsın."   // Kullanıcının kendi notu.
        )
        let crow = Skill(name: "", presetKey: "yoga.crow", status: .learning)
        let warrior = Skill(name: "", presetKey: "yoga.warrior2", status: .mastered)
        let spin = Skill(name: "", presetKey: "iceSkating.uprightSpin", status: .learning)

        for skill in [downwardDog, crow, warrior, spin] {
            context.insert(skill)
        }
        yoga.skills.append(contentsOf: [downwardDog, crow, warrior])
        skating.skills.append(spin)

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
                date: calendar.date(byAdding: .day, value: -2, to: .now) ?? .now,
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
