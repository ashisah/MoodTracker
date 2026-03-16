import SwiftUI

struct EntryDetailView: View {
    @EnvironmentObject private var store: MoodStore

    let entryID: UUID

    @State private var isEditing = false

    var body: some View {
        Group {
            if let entry = store.entry(for: entryID) {
                List {
                    Section("Summary") {
                        LabeledContent("Type", value: entry.kind.title)
                        LabeledContent("Logged At", value: entry.loggedAt.formatted(date: .abbreviated, time: .shortened))

                        if entry.kind == .overall {
                            LabeledContent("Period Start", value: (entry.periodStart ?? entry.loggedAt).formatted(date: .abbreviated, time: .shortened))
                            LabeledContent("Period End", value: (entry.periodEnd ?? entry.loggedAt).formatted(date: .abbreviated, time: .shortened))
                        }
                    }

                    Section("Emotions") {
                        if store.emotionNames(for: entry).isEmpty {
                            Text("No emotions selected")
                                .foregroundStyle(.secondary)
                        } else {
                            Text(store.emotionNames(for: entry).joined(separator: ", "))
                        }
                    }

                    Section("Factors") {
                        if store.factorNames(for: entry).isEmpty {
                            Text("No factors selected")
                                .foregroundStyle(.secondary)
                        } else {
                            Text(store.factorNames(for: entry).joined(separator: ", "))
                        }
                    }

                    Section("Journal Entry") {
                        if entry.notes.isEmpty {
                            Text("No journal text recorded")
                                .foregroundStyle(.secondary)
                        } else {
                            Text(entry.notes)
                                .textSelection(.enabled)
                        }
                    }
                }
                .navigationTitle("Entry Details")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Edit") {
                            isEditing = true
                        }
                    }
                }
                .sheet(isPresented: $isEditing) {
                    EntryEditorView(entry: entry)
                        .environmentObject(store)
                }
            } else {
                ContentUnavailableView("Entry Not Found", systemImage: "exclamationmark.triangle")
            }
        }
    }
}
