//
//  ParticipantDetailView.swift
//  iResearch
//
//  Created by Raul Correia on 11/06/2026.
//

import SwiftUI
import CoreData

struct ParticipantDetailView: View {
   @Environment(\.managedObjectContext) private var viewContext
   @ObservedObject var participant: Participant

   @State private var isEditing = false
   @State private var editedSpecies: String = ""
   @State private var editedSex: String = ""

   @AppStorage("speciesList") private var speciesListData: String = "Human,Rat,Mouse,Rabbit"

   var speciesList: [String] {
       speciesListData.split(separator: ",").map(String.init)
   }

   let sexOptions = ["Male", "Female", "Unknown"]

    var linkedProjects: [Project] {
        (participant.relParPro as? Set<Project>)?.sorted {
            ($0.projectName ?? "") < ($1.projectName ?? "")
        } ?? []
    }


   var body: some View {
       Form {
           // MARK: - Identity
           Section("Identity") {
               LabeledContent("Research ID") {
                   Text(String(format: "%03d", participant.researchID))
                       .foregroundStyle(.secondary)
               }

               if isEditing {
                   Picker("Species", selection: $editedSpecies) {
                       ForEach(speciesList, id: \.self) { Text($0).tag($0) }
                   }
                   Picker("Sex", selection: $editedSex) {
                       ForEach(sexOptions, id: \.self) { Text($0).tag($0) }
                   }
                   .pickerStyle(.segmented)
               } else {
                   LabeledContent("Species", value: participant.species ?? "Unknown")
                   LabeledContent("Sex", value: participant.sex ?? "Unknown")
               }
           }

           // MARK: - Timestamp
           if let timestamp = participant.timestamp {
               Section("Record") {
                   LabeledContent("Added") {
                       Text(timestamp, style: .date)
                           .foregroundStyle(.secondary)
                   }
               }
           }

           // MARK: - Linked Projects
           Section("Projects") {
               if linkedProjects.isEmpty {
                   Text("Not assigned to any project")
                       .foregroundStyle(.secondary)
               } else {
                   ForEach(linkedProjects) { project in
                       switch project.projectName {
                       case "Melody Valve UK":
                           NavigationLink(destination: MelodyValveUKView(participant: participant, project: project)) {
                               projectLabel(project)
                           }
                       case "Pentoxifylline":
                           NavigationLink(destination: PentoxifyllineRatView(participant: participant)) {
                               projectLabel(project)
                           }
                       default:
                           projectLabel(project)
                       }
                   }
               }
           }
       }
       .navigationTitle("Participant \(String(format: "%03d", participant.researchID))")
       .navigationBarTitleDisplayMode(.inline)
       .toolbar {
           ToolbarItem(placement: .navigationBarTrailing) {
               Button(isEditing ? "Done" : "Edit") {
                   if isEditing { saveChanges() }
                   else { enterEditMode() }
               }
           }
       }
   }

   private func enterEditMode() {
       editedSpecies = participant.species ?? "Human"
       editedSex = participant.sex ?? "Unknown"
       isEditing = true
   }
    
    private func projectLabel(_ project: Project) -> some View {
        HStack {
            Image(systemName: "folder.fill")
                .foregroundStyle(.tint)
            Text(project.projectName ?? "Unnamed Project")
        }
    }

   private func saveChanges() {
       participant.species = editedSpecies
       participant.sex = editedSex
       try? viewContext.save()
       isEditing = false
   }
}

