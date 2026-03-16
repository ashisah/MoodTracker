import SwiftUI

struct EntryEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: MoodStore

    let entry: MoodEntry?

    @State private var draft: MoodEntryDraft
    @State private var isAddingEmotion = false
    @State private var isAddingFactor = false
    @State private var newEmotionName = ""
    @State private var newFactorName = ""

    init(entry: MoodEntry? = nil) {
        self.entry = entry
        _draft = State(initialValue: MoodEntryDraft(entry: entry))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Entry Type") {
                    Picker("Type", selection: $draft.kind) {
                        ForEach(EntryKind.allCases) { kind in
                            Text(kind.title).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(draft.kind.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("When") {
                    DatePicker(
                        "Logged At",
                        selection: $draft.loggedAt,
                        displayedComponents: [.date, .hourAndMinute]
                    )

                    if draft.kind == .overall {
                        DatePicker(
                            "Period Start",
                            selection: $draft.periodStart,
                            displayedComponents: [.date, .hourAndMinute]
                        )

                        DatePicker(
                            "Period End",
                            selection: $draft.periodEnd,
                            in: draft.periodStart...,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                    }
                }

                TagSelectionSection(
                    title: "Emotions",
                    items: store.sortedEmotions,
                    selectedIDs: $draft.emotionIDs,
                    addAction: { isAddingEmotion = true }
                )

                TagSelectionSection(
                    title: "Factors",
                    items: store.sortedFactors,
                    selectedIDs: $draft.factorIDs,
                    addAction: { isAddingFactor = true }
                )

                Section("Journal Entry") {
                    TextEditor(text: $draft.notes)
                        .frame(minHeight: 180)
                }
            }
            .navigationTitle(entry == nil ? "New Entry" : "Edit Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        save()
                    }
                    .fontWeight(.semibold)
                }
            }
            .alert("Add Emotion", isPresented: $isAddingEmotion) {
                TextField("Emotion name", text: $newEmotionName)
                Button("Cancel", role: .cancel) {
                    newEmotionName = ""
                }
                Button("Add") {
                    addEmotion()
                }
            } message: {
                Text("Create a custom emotion and make it selectable in this entry.")
            }
            .alert("Add Factor", isPresented: $isAddingFactor) {
                TextField("Factor name", text: $newFactorName)
                Button("Cancel", role: .cancel) {
                    newFactorName = ""
                }
                Button("Add") {
                    addFactor()
                }
            } message: {
                Text("Create a custom factor that may be affecting your mood.")
            }
        }
    }

    private func save() {
        let savedEntry = MoodEntry(
            id: entry?.id ?? UUID(),
            kind: draft.kind,
            loggedAt: draft.loggedAt,
            periodStart: draft.kind == .overall ? draft.periodStart : nil,
            periodEnd: draft.kind == .overall ? draft.periodEnd : nil,
            emotionIDs: draft.emotionIDs.sorted { lhs, rhs in
                (store.emotionName(for: lhs) ?? "") < (store.emotionName(for: rhs) ?? "")
            },
            factorIDs: draft.factorIDs.sorted { lhs, rhs in
                (store.factorName(for: lhs) ?? "") < (store.factorName(for: rhs) ?? "")
            },
            notes: draft.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        store.upsertEntry(savedEntry)
        dismiss()
    }

    private func addEmotion() {
        if let item = store.addEmotion(named: newEmotionName) {
            toggle(item.id, in: &draft.emotionIDs)
        }
        newEmotionName = ""
    }

    private func addFactor() {
        if let item = store.addFactor(named: newFactorName) {
            toggle(item.id, in: &draft.factorIDs)
        }
        newFactorName = ""
    }

    private func toggle(_ id: UUID, in array: inout [UUID]) {
        if let index = array.firstIndex(of: id) {
            array.remove(at: index)
        } else {
            array.append(id)
        }
    }
}

private struct MoodEntryDraft {
    var kind: EntryKind
    var loggedAt: Date
    var periodStart: Date
    var periodEnd: Date
    var emotionIDs: [UUID]
    var factorIDs: [UUID]
    var notes: String

    init(entry: MoodEntry?) {
        let now = Date()
        kind = entry?.kind ?? .moment
        loggedAt = entry?.loggedAt ?? now
        periodStart = entry?.periodStart ?? entry?.loggedAt ?? now
        periodEnd = entry?.periodEnd ?? entry?.loggedAt ?? now
        emotionIDs = entry?.emotionIDs ?? []
        factorIDs = entry?.factorIDs ?? []
        notes = entry?.notes ?? ""
    }
}

private struct TagSelectionSection: View {
    let title: String
    let items: [CatalogItem]
    @Binding var selectedIDs: [UUID]
    let addAction: () -> Void

    private let columns = [GridItem(.adaptive(minimum: 110), alignment: .leading)]

    var body: some View {
        Section {
            if items.isEmpty {
                ContentUnavailableView(
                    "\(title) Empty",
                    systemImage: "square.grid.2x2",
                    description: Text("Add your own \(title.lowercased()) to start tracking them.")
                )
            } else {
                LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                    ForEach(items) { item in
                        Button {
                            toggle(item.id)
                        } label: {
                            Text(item.name)
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity)
                                .background(isSelected(item.id) ? Color.accentColor : Color(.secondarySystemFill))
                                .foregroundStyle(isSelected(item.id) ? .white : .primary)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }
        } header: {
            HStack {
                Text(title)
                Spacer()
                Button("Add") {
                    addAction()
                }
                .font(.caption.weight(.semibold))
            }
        }
    }

    private func isSelected(_ id: UUID) -> Bool {
        selectedIDs.contains(id)
    }

    private func toggle(_ id: UUID) {
        if let index = selectedIDs.firstIndex(of: id) {
            selectedIDs.remove(at: index)
        } else {
            selectedIDs.append(id)
        }
    }
}
