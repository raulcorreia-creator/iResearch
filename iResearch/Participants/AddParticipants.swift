//
//  AddParticipantView.swift
//  iResearch
//
//  Created by Raul Correia on 11/06/2026.
//

import SwiftUI
import CoreData

struct AddParticipantView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    // Fetch existing participants to auto-increment ID and build species list
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Participant.researchID, ascending: false)]
    ) private var participants: FetchedResults<Participant>

    @State private var selectedSpecies = "Human"
    @State private var selectedSex = "Unknown"
    @State private var showingAddSpecies = false
    @State private var newSpeciesName = ""

    // Default species list stored in UserDefaults, grows over time
    @AppStorage("speciesList") private var speciesListData: String = "Human,Rat,Mouse,Rabbit"

    var speciesList: [String] {
        speciesListData.split(separator: ",").map(String.init)
    }

    var nextResearchID: Int32 {
        let lastID = participants.first?.researchID ?? 0
        return lastID + 1
    }

    let sexOptions = ["Male", "Female", "Unknown"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Research ID") {
                    Text(String(format: "%03d", nextResearchID))
                        .foregroundStyle(.secondary)
                }

                Section("Species") {
                    Picker("Species", selection: $selectedSpecies) {
                        ForEach(speciesList, id: \.self) { species in
                            Text(species).tag(species)
                        }
                    }
                    .pickerStyle(.menu)

                    Button {
                        showingAddSpecies = true
                    } label: {
                        Label("Add new species", systemImage: "plus.circle")
                    }
                }

                Section("Sex") {
                    Picker("Sex", selection: $selectedSex) {
                        ForEach(sexOptions, id: \.self) { sex in
                            Text(sex).tag(sex)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("New Participant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
            .alert("New Species", isPresented: $showingAddSpecies) {
                TextField("Species name", text: $newSpeciesName)
                Button("Add") { addSpecies() }
                Button("Cancel", role: .cancel) { newSpeciesName = "" }
            } message: {
                Text("Enter the name of the new species to add to the list.")
            }
        }
    }

    private func addSpecies() {
        let trimmed = newSpeciesName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !speciesList.contains(trimmed) else {
            newSpeciesName = ""
            return
        }
        speciesListData += ",\(trimmed)"
        selectedSpecies = trimmed
        newSpeciesName = ""
    }


    var project: Project? = nil


    private func save() {
        let newParticipant = Participant(context: viewContext)
        newParticipant.researchID = nextResearchID
        newParticipant.species = selectedSpecies
        newParticipant.sex = selectedSex
        newParticipant.timestamp = Date()
        
        if let project {
            project.addToParticipants(newParticipant)
        }
        
        try? viewContext.save()
        dismiss()
    }

    
}

#Preview {
    AddParticipantView()
        .environment(\.managedObjectContext,
            PersistenceController.preview.container.viewContext)
}
