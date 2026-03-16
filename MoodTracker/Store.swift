import Foundation
import SwiftUI
import UniformTypeIdentifiers

final class MoodStore: ObservableObject {
    @Published private(set) var data: AppData

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let storeURL: URL

    init() {
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601

        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let directory = appSupport.appendingPathComponent("MoodTracker", isDirectory: true)
        self.storeURL = directory.appendingPathComponent("store.json")

        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let savedData = try Data(contentsOf: storeURL)
            data = try decoder.decode(AppData.self, from: savedData)
        } catch {
            data = .starter
            save()
        }
    }

    var sortedEntries: [MoodEntry] {
        data.entries.sorted { $0.loggedAt > $1.loggedAt }
    }

    var sortedEmotions: [CatalogItem] {
        data.emotions.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    var sortedFactors: [CatalogItem] {
        data.factors.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func entry(for id: UUID) -> MoodEntry? {
        data.entries.first { $0.id == id }
    }

    func emotionName(for id: UUID) -> String? {
        data.emotions.first { $0.id == id }?.name
    }

    func factorName(for id: UUID) -> String? {
        data.factors.first { $0.id == id }?.name
    }

    func emotionNames(for entry: MoodEntry) -> [String] {
        entry.emotionIDs.compactMap(emotionName(for:))
    }

    func factorNames(for entry: MoodEntry) -> [String] {
        entry.factorIDs.compactMap(factorName(for:))
    }

    @discardableResult
    func addEmotion(named name: String) -> CatalogItem? {
        addCatalogItem(named: name, to: \.emotions)
    }

    @discardableResult
    func addFactor(named name: String) -> CatalogItem? {
        addCatalogItem(named: name, to: \.factors)
    }

    func deleteEmotions(ids: [UUID]) {
        data.emotions.removeAll { ids.contains($0.id) }
        for index in data.entries.indices {
            data.entries[index].emotionIDs.removeAll { ids.contains($0) }
        }
        save()
    }

    func deleteFactors(ids: [UUID]) {
        data.factors.removeAll { ids.contains($0.id) }
        for index in data.entries.indices {
            data.entries[index].factorIDs.removeAll { ids.contains($0) }
        }
        save()
    }

    func upsertEntry(_ entry: MoodEntry) {
        if let index = data.entries.firstIndex(where: { $0.id == entry.id }) {
            data.entries[index] = entry
        } else {
            data.entries.append(entry)
        }
        save()
    }

    func deleteEntries(ids: [UUID]) {
        data.entries.removeAll { ids.contains($0.id) }
        save()
    }

    func exportMoodTable() throws -> ExportDocument {
        let header = [
            "entry_id",
            "entry_type",
            "logged_at",
            "period_start",
            "period_end",
            "emotions",
            "factors"
        ]

        let rows = sortedEntries.map { entry in
            [
                entry.id.uuidString,
                entry.kind.title,
                entry.loggedAt.iso8601String,
                entry.periodStart?.iso8601String ?? "",
                entry.periodEnd?.iso8601String ?? "",
                emotionNames(for: entry).joined(separator: "|"),
                factorNames(for: entry).joined(separator: "|")
            ].map(csvEscape).joined(separator: ",")
        }

        let csv = ([header.joined(separator: ",")] + rows).joined(separator: "\n")
        return ExportDocument(data: Data(csv.utf8), contentType: .commaSeparatedText)
    }

    func exportJournalJSON() throws -> ExportDocument {
        let payload = Dictionary(uniqueKeysWithValues: sortedEntries.map { entry in
            (
                entry.id.uuidString,
                JournalExportEntry(
                    entryType: entry.kind.title,
                    loggedAt: entry.loggedAt.iso8601String,
                    periodStart: entry.periodStart?.iso8601String,
                    periodEnd: entry.periodEnd?.iso8601String,
                    text: entry.notes
                )
            )
        })

        let json = try encoder.encode(payload)
        return ExportDocument(data: json, contentType: .json)
    }

    private func save() {
        do {
            let encoded = try encoder.encode(data)
            try encoded.write(to: storeURL, options: .atomic)
        } catch {
            assertionFailure("Unable to save mood tracker data: \(error)")
        }
    }

    private func addCatalogItem(
        named name: String,
        to keyPath: WritableKeyPath<AppData, [CatalogItem]>
    ) -> CatalogItem? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if let existing = data[keyPath: keyPath].first(where: { $0.name.caseInsensitiveCompare(trimmed) == .orderedSame }) {
            return existing
        }

        let item = CatalogItem(name: trimmed)
        data[keyPath: keyPath].append(item)
        save()
        return item
    }

    private func csvEscape(_ value: String) -> String {
        let escaped = value.replacingOccurrences(of: "\"", with: "\"\"")
        return "\"\(escaped)\""
    }
}

private struct JournalExportEntry: Codable {
    let entryType: String
    let loggedAt: String
    let periodStart: String?
    let periodEnd: String?
    let text: String
}

struct ExportDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.commaSeparatedText, .json] }

    let data: Data
    let contentType: UTType

    init(data: Data, contentType: UTType) {
        self.data = data
        self.contentType = contentType
    }

    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
        contentType = configuration.contentType
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

private extension Date {
    var iso8601String: String {
        ISO8601DateFormatter().string(from: self)
    }
}
