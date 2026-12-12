//
//  PresetCatalog.swift
//  FrameFlow
//

import Foundation

// MARK: - Dil

/// Uygulamanın o an kullandığı dil.
///
/// `Bundle.main.preferredLocalizations` uygulamanın desteklediği diller arasından
/// kullanıcının seçtiğini verir (iOS Ayarlar → FlowSide → Dil). Desteklenmeyen
/// bir dil seçilirse iOS yedek dile döner: target'taki `DEVELOPMENT_LANGUAGE = en`
/// sayesinde İngilizce (kaynak metinler yine Türkçe yazılır).
nonisolated enum AppLanguage: Sendable {
    case turkish
    case english

    static var current: AppLanguage {
        Bundle.main.preferredLocalizations.first?.hasPrefix("en") == true ? .english : .turkish
    }
}

/// İki dilde yazılmış bir metin. Hazır içerik (branş ve hareket adları) UI metinlerinden
/// farklı olarak veridir; iki dili yan yana tutmak okumayı ve eklemeyi kolaylaştırır.
nonisolated struct LocalizedText: Sendable {
    let tr: String
    let en: String

    init(_ tr: String, _ en: String) {
        self.tr = tr
        self.en = en
    }

    /// O anki uygulama dilindeki metin.
    var resolved: String {
        AppLanguage.current == .english ? en : tr
    }

    /// Verilen metin bu iki dilden birine eşit mi (büyük/küçük harf duyarsız)?
    func matches(_ text: String) -> Bool {
        tr.caseInsensitiveCompare(text) == .orderedSame || en.caseInsensitiveCompare(text) == .orderedSame
    }
}

// MARK: - Hazır içerik tipleri

/// Hazır bir hareket. `key` kalıcıdır: veritabanında saklanır, asla değiştirilmemeli.
nonisolated struct PresetMove: Sendable {
    let key: String
    let name: LocalizedText
    let note: LocalizedText
}

/// "Branş ekle" ekranındaki hazır branş ve içindeki hazır hareketler.
/// Veritabanı modeli değil; seçilince ondan bir `Discipline` oluşturulur.
nonisolated struct DisciplinePreset: Sendable, Identifiable {
    let key: String
    let name: LocalizedText
    let symbolName: String
    let moves: [PresetMove]

    var id: String { key }

    static let customSymbolName = "figure.mixed.cardio"
}

// MARK: - Katalog

nonisolated enum PresetCatalog {
    static func discipline(forKey key: String?) -> DisciplinePreset? {
        guard let key else { return nil }
        return disciplinesByKey[key]
    }

    static func move(forKey key: String?) -> PresetMove? {
        guard let key else { return nil }
        return movesByKey[key]
    }

    private static let disciplinesByKey: [String: DisciplinePreset] =
        Dictionary(uniqueKeysWithValues: disciplines.map { ($0.key, $0) })

    private static let movesByKey: [String: PresetMove] =
        Dictionary(uniqueKeysWithValues: disciplines.flatMap(\.moves).map { ($0.key, $0) })

    /// Kısa yazmak için yardımcı.
    private static func move(_ key: String, _ nameTR: String, _ nameEN: String, _ noteTR: String, _ noteEN: String) -> PresetMove {
        PresetMove(key: key, name: LocalizedText(nameTR, nameEN), note: LocalizedText(noteTR, noteEN))
    }

    static let disciplines: [DisciplinePreset] = [
        DisciplinePreset(
            key: "yoga",
            name: LocalizedText("Yoga", "Yoga"),
            symbolName: "figure.yoga",
            moves: [
                move("yoga.downwardDog", "Aşağı Bakan Köpek", "Downward-Facing Dog",
                     "Sırt düz, topuklar yere doğru uzansın.", "Long spine, heels reaching toward the floor."),
                move("yoga.warrior1", "Savaşçı I", "Warrior I",
                     "Kalça öne dönük, arka topuk yere basıyor.", "Hips square forward, back heel grounded."),
                move("yoga.warrior2", "Savaşçı II", "Warrior II",
                     "Ön diz bileğin üstünde, kollar yere paralel.", "Front knee over the ankle, arms parallel to the floor."),
                move("yoga.warrior3", "Savaşçı III", "Warrior III",
                     "Gövde ve arka bacak tek çizgide.", "Torso and back leg in one straight line."),
                move("yoga.triangle", "Üçgen Duruşu", "Triangle Pose",
                     "İki bacak düz, gövde yana doğru uzasın.", "Both legs straight, torso lengthening sideways."),
                move("yoga.tree", "Ağaç Duruşu", "Tree Pose",
                     "Kalçalar düz, denge ekseni sabit.", "Level hips, steady balance line."),
                move("yoga.cobra", "Kobra", "Cobra Pose",
                     "Omuzlar kulaklardan uzak, göğüs açık.", "Shoulders away from the ears, chest open."),
                move("yoga.halfMoon", "Yarım Ay", "Half Moon",
                     "Kalçalar üst üste, bakış yukarı.", "Hips stacked, gaze up."),
                move("yoga.eagle", "Kartal", "Eagle Pose",
                     "Diz bükülü, dirsekler omuz hizasında.", "Knee bent, elbows at shoulder height."),
                move("yoga.boat", "Kayık", "Boat Pose",
                     "Sırt düz, bacaklar yaklaşık 45°.", "Straight back, legs at about 45°."),
                move("yoga.crow", "Karga Duruşu", "Crow Pose",
                     "Dizler üst kollara yaslı, bakış ileride.", "Knees on the upper arms, gaze forward."),
                move("yoga.headstand", "Baş Duruşu", "Headstand",
                     "Ağırlık önkollarda, bel düz.", "Weight in the forearms, neutral lower back."),
                move("yoga.wheel", "Tekerlek Duruşu", "Wheel Pose",
                     "Kollar düz, göğüs açık.", "Straight arms, open chest."),
                move("yoga.dancer", "Dansçı Duruşu", "Dancer's Pose",
                     "Göğüs açık, kalçalar düz.", "Open chest, level hips."),
                move("yoga.splits", "Spagat", "Front Splits",
                     "Kalça öne dönük, arka bacak düz.", "Hips square, back leg straight."),
            ]
        ),
        DisciplinePreset(
            key: "pilates",
            name: LocalizedText("Pilates", "Pilates"),
            symbolName: "figure.pilates",
            moves: [
                move("pilates.hundred", "Hundred", "The Hundred",
                     "Bel yere yakın, kollar ritmik pompalıyor.", "Lower back anchored, arms pumping steadily."),
                move("pilates.rollUp", "Roll Up", "Roll Up",
                     "Omur omur kalk, momentum yok.", "Peel up one vertebra at a time, no momentum."),
                move("pilates.singleLegCircle", "Tek Bacak Çember", "Single Leg Circle",
                     "Kalça sabit, çember küçük ve kontrollü.", "Pelvis still, small controlled circle."),
                move("pilates.spineStretch", "Omurga Esnetme", "Spine Stretch Forward",
                     "Oturma kemiklerinden uzan, omuzlar gevşek.", "Lift from the sit bones, relaxed shoulders."),
                move("pilates.saw", "Testere", "Saw",
                     "Kalçalar yerde, dönüş belden değil göğüsten.", "Hips grounded, rotate from the ribs."),
                move("pilates.swan", "Kuğu", "Swan",
                     "Göğüs açık, bel sıkışmıyor.", "Open chest without pinching the lower back."),
                move("pilates.teaser", "Teaser", "Teaser",
                     "Bacaklar ve gövde V şeklinde.", "Legs and torso form a V."),
                move("pilates.sidePlank", "Yan Plank", "Side Plank",
                     "Omuzdan topuğa düz çizgi.", "Straight line from shoulder to heel."),
                move("pilates.swimming", "Yüzme", "Swimming",
                     "Karın içeride, kol ve bacaklar uzun.", "Engaged core, long arms and legs."),
                move("pilates.jackknife", "Çakı", "Jackknife",
                     "Kalça omuzların üstünde, bacaklar dik.", "Hips over shoulders, legs vertical."),
            ]
        ),
        DisciplinePreset(
            key: "iceSkating",
            name: LocalizedText("Buz pateni", "Ice skating"),
            symbolName: "figure.ice.skating",
            moves: [
                move("iceSkating.waltzJump", "Vals Atlayışı", "Waltz Jump",
                     "Ön dıştan kalkış, geri dıştan temiz iniş.", "Forward outside takeoff, clean back outside landing."),
                move("iceSkating.salchow", "Salchow", "Salchow",
                     "Serbest bacak savrulup kalkışa yardım ediyor.", "Free leg swings through to lift the jump."),
                move("iceSkating.toeLoop", "Toe Loop", "Toe Loop",
                     "Kazık düz, kollar hızlı toplanıyor.", "Straight toe pick, fast arm wrap."),
                move("iceSkating.loop", "Loop", "Loop",
                     "Kalçalar kapalı, dönüş ekseni dik.", "Hips closed, vertical rotation axis."),
                move("iceSkating.flip", "Flip", "Flip",
                     "Kalkış kenarı içte, kazık arkada.", "Inside edge takeoff, pick behind."),
                move("iceSkating.lutz", "Lutz", "Lutz",
                     "Kalkış kenarı dışta, omuzlar karşı yönde.", "Outside edge takeoff, counter-rotated shoulders."),
                move("iceSkating.axel", "Axel", "Axel",
                     "Öne doğru kalkış, diz yukarı sürülüyor.", "Forward takeoff, drive the free knee up."),
                move("iceSkating.uprightSpin", "Dik Pirouette", "Upright Spin",
                     "Merkez tek noktada, gövde dik.", "Centered on one spot, tall torso."),
                move("iceSkating.sitSpin", "Oturma Pirouette", "Sit Spin",
                     "Oturan bacağın uyluğu buza paralel.", "Skating thigh parallel to the ice."),
                move("iceSkating.camelSpin", "Deve Pirouette", "Camel Spin",
                     "Gövde ve serbest bacak buza paralel.", "Torso and free leg parallel to the ice."),
                move("iceSkating.spiral", "Spiral", "Spiral",
                     "Serbest bacak kalçanın üstünde, kenar sabit.", "Free leg above the hip, steady edge."),
            ]
        ),
        DisciplinePreset(
            key: "flexibility",
            name: LocalizedText("Esneklik", "Flexibility"),
            symbolName: "figure.flexibility",
            moves: [
                move("flexibility.frontSplits", "Ön Spagat", "Front Splits",
                     "Kalça öne dönük, iki diz düz.", "Hips square, both knees straight."),
                move("flexibility.middleSplits", "Orta Spagat", "Middle Splits",
                     "Kalça bacaklarla aynı hizada, dizler yukarı bakıyor.", "Hips in line with the legs, knees facing up."),
                move("flexibility.bridge", "Köprü", "Bridge",
                     "Omuzlar ellerin üstünde, kollar düz.", "Shoulders over the hands, straight arms."),
                move("flexibility.pike", "Pike Esnetme", "Pike Stretch",
                     "Bacaklar düz, eğilme kalçadan.", "Straight legs, fold from the hips."),
                move("flexibility.pancake", "Pancake", "Pancake",
                     "Sırt düz, göğüs yere doğru.", "Flat back, chest toward the floor."),
                move("flexibility.needle", "İğne", "Needle",
                     "Ayakta bacak düz, kalçalar kare.", "Standing leg straight, hips square."),
                move("flexibility.standingBackbend", "Ayakta Geriye Eğilme", "Standing Backbend",
                     "Kalça öne, eğilme göğüsten.", "Hips forward, bend through the upper back."),
                move("flexibility.shoulderOpener", "Omuz Açma", "Shoulder Opener",
                     "Kaburgalar içeride, kollar kulakların yanında.", "Ribs in, arms beside the ears."),
            ]
        ),
        DisciplinePreset(
            key: "dance",
            name: LocalizedText("Dans", "Dance"),
            symbolName: "figure.dance",
            moves: [
                move("dance.plie", "Plié", "Plié",
                     "Dizler ayak parmaklarının üstünde, sırt dik.", "Knees over the toes, upright spine."),
                move("dance.tendu", "Tendu", "Tendu",
                     "Ayak yerden ayrılmadan uzanıyor.", "Foot stretches without leaving the floor."),
                move("dance.passe", "Passé", "Passé",
                     "Diz yana açık, parmak dizin yanında.", "Knee turned out, toe at the knee."),
                move("dance.pirouette", "Pirouette", "Pirouette",
                     "Tek noktaya bakış, eksen dik.", "Spot one point, vertical axis."),
                move("dance.arabesque", "Arabesk", "Arabesque",
                     "Arka bacak uzun, göğüs yukarı.", "Long back leg, lifted chest."),
                move("dance.attitude", "Attitude", "Attitude",
                     "Diz serbest ayaktan yüksek.", "Knee higher than the free foot."),
                move("dance.developpe", "Développé", "Développé",
                     "Bacak passé'den yavaşça açılıyor.", "Leg unfolds slowly from passé."),
                move("dance.grandJete", "Grand Jeté", "Grand Jeté",
                     "Havada iki bacak düz, spagat açısı.", "Both legs straight in the air, split angle."),
                move("dance.fouette", "Fouetté", "Fouetté",
                     "Serbest bacak dizden açılıp kapanıyor.", "Free leg whips out from the knee."),
                move("dance.chaineTurns", "Chaîné Dönüşleri", "Chaîné Turns",
                     "Bacaklar yakın, baş hızlı dönüyor.", "Legs together, quick spot."),
            ]
        ),
        DisciplinePreset(
            key: "calisthenics",
            name: LocalizedText("Calisthenics", "Calisthenics"),
            symbolName: "figure.strengthtraining.functional",
            moves: [
                move("calisthenics.handstand", "Amut", "Handstand",
                     "Bilekten ayak bileğine düz çizgi.", "Straight line from wrists to ankles."),
                move("calisthenics.lSit", "L-Sit", "L-Sit",
                     "Bacaklar yere paralel, omuzlar aşağıda.", "Legs parallel to the floor, shoulders down."),
                move("calisthenics.frontLever", "Front Lever", "Front Lever",
                     "Vücut yere paralel, kalça düşmüyor.", "Body parallel to the floor, hips level."),
                move("calisthenics.backLever", "Back Lever", "Back Lever",
                     "Kalça açık, vücut tek çizgi.", "Open hips, one straight line."),
                move("calisthenics.planche", "Planche", "Planche",
                     "Omuzlar ellerin önünde, kollar düz.", "Shoulders ahead of the hands, straight arms."),
                move("calisthenics.muscleUp", "Muscle-up", "Muscle-up",
                     "Geçiş göğüsten, dirsekler hızla öne.", "Chest leads the transition, elbows snap forward."),
                move("calisthenics.humanFlag", "İnsan Bayrağı", "Human Flag",
                     "Vücut yere paralel, alt kol itiyor.", "Body parallel to the floor, bottom arm pushes."),
                move("calisthenics.pistolSquat", "Pistol Squat", "Pistol Squat",
                     "Topuk yerde, diz ayakla aynı yönde.", "Heel down, knee tracking the foot."),
                move("calisthenics.pullUp", "Barfiks", "Pull-up",
                     "Çene barın üstünde, sallanma yok.", "Chin over the bar, no swinging."),
                move("calisthenics.dip", "Dips", "Dip",
                     "Omuzlar dirsek hizasına iniyor.", "Shoulders lower to elbow height."),
            ]
        ),
        DisciplinePreset(
            key: "gymnastics",
            name: LocalizedText("Jimnastik", "Gymnastics"),
            symbolName: "figure.gymnastics",
            moves: [
                move("gymnastics.forwardRoll", "Öne Takla", "Forward Roll",
                     "Çene göğüste, yuvarlak sırt.", "Chin tucked, rounded back."),
                move("gymnastics.backwardRoll", "Geriye Takla", "Backward Roll",
                     "Eller kulak yanında, itiş güçlü.", "Hands by the ears, strong push."),
                move("gymnastics.cartwheel", "Çember", "Cartwheel",
                     "Eller ve ayaklar tek çizgide.", "Hands and feet on one line."),
                move("gymnastics.roundOff", "Round-off", "Round-off",
                     "İki ayak birlikte iniyor, yön değişiyor.", "Feet land together, facing back."),
                move("gymnastics.frontWalkover", "Öne Köprü Geçişi", "Front Walkover",
                     "Bacaklar spagat açısında geçiyor.", "Legs pass through a split."),
                move("gymnastics.backWalkover", "Geriye Köprü Geçişi", "Back Walkover",
                     "Kalça öne, omuzlar açık.", "Hips forward, open shoulders."),
                move("gymnastics.backHandspring", "Geriye Flik Flak", "Back Handspring",
                     "Kalçadan geri oturuş, kollar kulak yanında.", "Sit back from the hips, arms by the ears."),
                move("gymnastics.aerialCartwheel", "Elsiz Çember", "Aerial Cartwheel",
                     "Yüksek tekme, gövde yere paralel geçiyor.", "High kick, torso passes level."),
            ]
        ),
        DisciplinePreset(
            key: "poleAerial",
            name: LocalizedText("Pole ve Aerial", "Pole and aerial"),
            symbolName: "figure.climbing",
            moves: [
                move("poleAerial.climb", "Tırmanış", "Climb",
                     "Ayaklar sıkıca kilitli, kollar düz kalıyor.", "Feet locked tight, straight arms."),
                move("poleAerial.firemanSpin", "Fireman Spin", "Fireman Spin",
                     "Dizler bara sarılı, gövde dik.", "Knees hug the pole, upright torso."),
                move("poleAerial.chairSpin", "Chair Spin", "Chair Spin",
                     "Dizler bükülü, oturur pozisyon.", "Knees bent in a seated shape."),
                move("poleAerial.invert", "Ters Duruş", "Invert",
                     "Kalça elleri geçiyor, kontrollü çıkış.", "Hips pass the hands, controlled lift."),
                move("poleAerial.ayesha", "Ayesha", "Ayesha",
                     "Kollar düz, bacaklar açık.", "Straight arms, open legs."),
                move("poleAerial.superman", "Superman", "Superman",
                     "Gövde yere paralel, bacak kilitli.", "Torso parallel to the floor, leg locked."),
                move("poleAerial.footLock", "Ayak Kilidi", "Foot Lock",
                     "Kumaş ayağın üstünde sıkıca sarılı.", "Fabric wrapped snugly over the foot."),
                move("poleAerial.hipKey", "Hip Key", "Hip Key",
                     "Kalça kumaşın içinde, ters dönüş kontrollü.", "Hip hooked in the fabric, controlled invert."),
            ]
        ),
    ]
}
