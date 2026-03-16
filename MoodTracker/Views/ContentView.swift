import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            EntriesHomeView()
                .tabItem {
                    Label("Entries", systemImage: "list.bullet.clipboard")
                }

            CatalogManagementView()
                .tabItem {
                    Label("Catalog", systemImage: "slider.horizontal.3")
                }

            ExportView()
                .tabItem {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
        }
    }
}

private struct EntriesHomeView: View {
    @EnvironmentObject private var store: MoodStore
    @State private var isPresentingEditor = false
    @State private var editingEntry: MoodEntry?

    var body: some View {
        NavigationStack {
            Group {
                if store.sortedEntries.isEmpty {
                    ContentUnavailableView(
                        "No Entries Yet",
                        systemImage: "heart.text.square",
                        description: Text("Track moods in the moment, reflect on a day or time period, and add journal notes whenever you need them.")
                    )
                } else {
                    List {
                        ForEach(store.sortedEntries) { entry in
                            NavigationLink {
                                EntryDetailView(entryID: entry.id)
                            } label: {
                                EntryRow(entry: entry)
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                Button("Edit") {
                                    editingEntry = entry
                                    isPresentingEditor = true
                                }
                                .tint(.blue)
                            }
                        }
                        .onDelete(perform: deleteEntries)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Mood Tracker")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editingEntry = nil
                        isPresentingEditor = true
                    } label: {
                        Label("New Entry", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingEditor) {
                EntryEditorView(entry: editingEntry)
                    .environmentObject(store)
            }
        }
    }

    private func deleteEntries(at offsets: IndexSet) {
        let ids = offsets.map { store.sortedEntries[$0].id }
        store.deleteEntries(ids: ids)
    }
}

private struct EntryRow: View {
    @EnvironmentObject private var store: MoodStore

    let entry: MoodEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(entry.kind.title)
                    .font(.headline)
                Spacer()
                Text(entry.loggedAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !store.emotionNames(for: entry).isEmpty {
                Text(store.emotionNames(for: entry).joined(separator: ", "))
                    .font(.subheadline)
            }

            if !store.factorNames(for: entry).isEmpty {
                Text("Factors: \(store.factorNames(for: entry).joined(separator: ", "))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !entry.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(entry.notes)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}
