import SwiftUI
import UniformTypeIdentifiers

struct ExportView: View {
    @EnvironmentObject private var store: MoodStore

    @State private var exportDocument: ExportDocument?
    @State private var exportContentType: UTType = .json
    @State private var exportFilename = "mood-tracker-export"
    @State private var isExporting = false
    @State private var exportMessage: String?

    var body: some View {
        NavigationStack {
            List {
                Section("Available Exports") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Mood & Factor Table")
                            .font(.headline)
                        Text("CSV with entry type, timestamps, selected emotions, and selected factors for spreadsheet analysis.")
                            .foregroundStyle(.secondary)
                        Button("Export CSV") {
                            startMoodExport()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.vertical, 4)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Journal Text Export")
                            .font(.headline)
                        Text("JSON keyed by journal entry ID so text notes can be analyzed separately from the tabular mood data.")
                            .foregroundStyle(.secondary)
                        Button("Export JSON") {
                            startJournalExport()
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(.vertical, 4)
                }

                Section("Current Library") {
                    LabeledContent("Entries", value: "\(store.sortedEntries.count)")
                    LabeledContent("Emotions", value: "\(store.sortedEmotions.count)")
                    LabeledContent("Factors", value: "\(store.sortedFactors.count)")
                }

                if let exportMessage {
                    Section("Status") {
                        Text(exportMessage)
                    }
                }
            }
            .navigationTitle("Export")
            .fileExporter(
                isPresented: $isExporting,
                document: exportDocument,
                contentType: exportContentType,
                defaultFilename: exportFilename
            ) { result in
                switch result {
                case .success:
                    exportMessage = "Export completed."
                case .failure(let error):
                    exportMessage = "Export failed: \(error.localizedDescription)"
                }
            }
        }
    }

    private func startMoodExport() {
        do {
            exportDocument = try store.exportMoodTable()
            exportContentType = .commaSeparatedText
            exportFilename = "mood-factor-export"
            isExporting = true
        } catch {
            exportMessage = "Unable to prepare CSV export."
        }
    }

    private func startJournalExport() {
        do {
            exportDocument = try store.exportJournalJSON()
            exportContentType = .json
            exportFilename = "journal-export"
            isExporting = true
        } catch {
            exportMessage = "Unable to prepare JSON export."
        }
    }
}
