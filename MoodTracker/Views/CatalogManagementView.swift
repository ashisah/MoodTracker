import SwiftUI

struct CatalogManagementView: View {
    @EnvironmentObject private var store: MoodStore

    @State private var isAddingEmotion = false
    @State private var isAddingFactor = false
    @State private var newEmotionName = ""
    @State private var newFactorName = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(store.sortedEmotions) { emotion in
                        Text(emotion.name)
                    }
                    .onDelete(perform: deleteEmotions)
                } header: {
                    HStack {
                        Text("Emotions")
                        Spacer()
                        Button("Add") {
                            isAddingEmotion = true
                        }
                    }
                } footer: {
                    Text("Deleting an emotion removes it from future selection and from existing entries.")
                }

                Section {
                    ForEach(store.sortedFactors) { factor in
                        Text(factor.name)
                    }
                    .onDelete(perform: deleteFactors)
                } header: {
                    HStack {
                        Text("Factors")
                        Spacer()
                        Button("Add") {
                            isAddingFactor = true
                        }
                    }
                } footer: {
                    Text("Use factors to track what may be contributing to your emotional state.")
                }
            }
            .navigationTitle("Catalog")
            .alert("Add Emotion", isPresented: $isAddingEmotion) {
                TextField("Emotion name", text: $newEmotionName)
                Button("Cancel", role: .cancel) {
                    newEmotionName = ""
                }
                Button("Add") {
                    store.addEmotion(named: newEmotionName)
                    newEmotionName = ""
                }
            }
            .alert("Add Factor", isPresented: $isAddingFactor) {
                TextField("Factor name", text: $newFactorName)
                Button("Cancel", role: .cancel) {
                    newFactorName = ""
                }
                Button("Add") {
                    store.addFactor(named: newFactorName)
                    newFactorName = ""
                }
            }
        }
    }

    private func deleteEmotions(at offsets: IndexSet) {
        let ids = offsets.map { store.sortedEmotions[$0].id }
        store.deleteEmotions(ids: ids)
    }

    private func deleteFactors(at offsets: IndexSet) {
        let ids = offsets.map { store.sortedFactors[$0].id }
        store.deleteFactors(ids: ids)
    }
}
