import Foundation

enum EntryKind: String, Codable, CaseIterable, Identifiable {
    case moment
    case overall

    var id: String { rawValue }

    var title: String {
        switch self {
        case .moment:
            "In the Moment"
        case .overall:
            "Overall Reflection"
        }
    }

    var subtitle: String {
        switch self {
        case .moment:
            "How you feel right now"
        case .overall:
            "How you felt across a day or time period"
        }
    }
}

struct CatalogItem: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    let createdAt: Date

    init(id: UUID = UUID(), name: String, createdAt: Date = .now) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
    }
}

struct MoodEntry: Identifiable, Codable, Hashable {
    let id: UUID
    var kind: EntryKind
    var loggedAt: Date
    var periodStart: Date?
    var periodEnd: Date?
    var emotionIDs: [UUID]
    var factorIDs: [UUID]
    var notes: String

    init(
        id: UUID = UUID(),
        kind: EntryKind,
        loggedAt: Date,
        periodStart: Date? = nil,
        periodEnd: Date? = nil,
        emotionIDs: [UUID],
        factorIDs: [UUID],
        notes: String
    ) {
        self.id = id
        self.kind = kind
        self.loggedAt = loggedAt
        self.periodStart = periodStart
        self.periodEnd = periodEnd
        self.emotionIDs = emotionIDs
        self.factorIDs = factorIDs
        self.notes = notes
    }
}

struct AppData: Codable {
    var emotions: [CatalogItem]
    var factors: [CatalogItem]
    var entries: [MoodEntry]

    static let starter = AppData(
        emotions: [
            "Happy", "Joyful", "Calm", "Content", "Excited", "Hopeful",
            "Grateful", "Stressed", "Overwhelmed", "Anxious", "Sad",
            "Angry", "Lonely", "Tired"
        ].map { CatalogItem(name: $0) },
        factors: [
            "Work", "School", "Relationships", "Family", "Sleep", "Health",
            "Finances", "Exercise", "Social Life", "Weather", "Routine",
            "Travel", "Food", "Self-care"
        ].map { CatalogItem(name: $0) },
        entries: []
    )
}
