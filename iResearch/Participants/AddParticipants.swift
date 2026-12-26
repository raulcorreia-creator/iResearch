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

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Participant.researchID, ascending: false)]
    ) private var participants: FetchedResults<Participant>

    @State private var selectedSpecies = "Human"
    @State private var selectedSex = "Unknown"
    @State private var showingAddSpecies = false
    @State private var newSpeciesName = ""
    @State private var selectedSubspecies = ""
    @State private var showingAddSubspecies = false
    @State private var newSubspeciesName = ""

    @AppStorage("speciesList") private var speciesListData: String = "Human,Rat,Mouse,Rabbit"
    @AppStorage("subspeciesList") private var subspeciesListData: String = ""

    var speciesList: [String] {
        speciesListData.split(separator: ",").map(String.init)
    }

    var subspeciesList: [String] {
        subspeciesListData.split(separator: ",").map(String.init)
    }

    var nextResearchID: Int16 {
        let lastID = participants.first?.researchID ?? 0
        return lastID + 1
    }

    let sexOptions = ["Male", "Female", "Unknown"]

    var project: Project? = nil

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
                Section("Subspecies") {
                    if subspeciesList.isEmpty {
                        Text("No subspecies defined")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Subspecies", selection: $selectedSubspecies) {
                            Text("None").tag("")
                            ForEach(subspeciesList, id: \.self) { sub in
                                Text(sub).tag(sub)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    Button {
                        showingAddSubspecies = true
                    } label: {
                        Label("Add new subspecies", systemImage: "plus.circle")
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

                if selectedSpecies.lowercased() == "human" {
                    Section {
                        HStack {
                            Image(systemName: "person.fill.checkmark")
                                .foregroundStyle(.tint)
                            Text("A Human Subject record will be created automatically")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                if selectedSpecies.lowercased() == "rat" {
                    Section {
                        HStack {
                            Image(systemName: "pawprint.fill")
                                .foregroundStyle(.tint)
                            Text("A Rat record will be created automatically")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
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
            .alert("New Subspecies", isPresented: $showingAddSubspecies) {
                TextField("Subspecies name", text: $newSubspeciesName)
                Button("Add") { addSubspecies() }
                Button("Cancel", role: .cancel) { newSubspeciesName = "" }
            } message: {
                Text("Enter the name of the new subspecies.")
            }
        }
    }

    // MARK: - Private Functions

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

    private func addSubspecies() {
        let trimmed = newSubspeciesName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !subspeciesList.contains(trimmed) else {
            newSubspeciesName = ""
            return
        }
        subspeciesListData += subspeciesListData.isEmpty ? trimmed : ",\(trimmed)"
        selectedSubspecies = trimmed
        newSubspeciesName = ""
    }

    private func save() {
        let newParticipant = Participant(context: viewContext)
        newParticipant.participantUUID = UUID()
        newParticipant.researchID = nextResearchID
        newParticipant.species = selectedSpecies
        newParticipant.sex = selectedSex
        newParticipant.timestamp = Date()
        newParticipant.subspecies = selectedSubspecies.isEmpty ? nil : selectedSubspecies

        if selectedSpecies.lowercased() == "human" {
            let humanSubject = HumanSubject(context: viewContext)
            humanSubject.humanUUID = UUID()
            humanSubject.timestamp = Date()
            humanSubject.relHumPar = newParticipant
            newParticipant.relParHum = humanSubject
        }
        
        if selectedSpecies.lowercased() == "rat" {
            let rat = Rats(context: viewContext)
            rat.ratUUID = UUID()
            rat.timestamp = Date()
            rat.ratID = nextRatID()
            rat.researchID = newParticipant.researchID
            rat.subspecies = newParticipant.subspecies
            rat.relRatPar = newParticipant
            newParticipant.relParRat = rat
        }
        
        if let project {
            project.addToParticipants(newParticipant)
        }

        try? viewContext.save()
        dismiss()
    }
    private func nextRatID() -> Int16 {
        let request: NSFetchRequest<Rats> = Rats.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "ratID", ascending: false)]
        request.fetchLimit = 1
        let maxID = (try? viewContext.fetch(request).first?.ratID) ?? 0
        return maxID + 1
    }
}

#Preview {
    AddParticipantView()
        .environment(\.managedObjectContext,
            PersistenceController.preview.container.viewContext)
}
