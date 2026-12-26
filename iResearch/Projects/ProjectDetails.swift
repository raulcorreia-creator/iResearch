//
//  ProjectDetailView.swift
//  iResearch
//
//  Created by Raul Correia on 11/06/2026.
//

import SwiftUI
import CoreData

struct ProjectDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var project: Project

    @State private var isEditing = false
    @State private var editedName = ""
    @State private var editedID = ""
    @State private var editedColor: Color = .blue
    @State private var showingAddNewParticipant = false
    @State private var showingLinkParticipant = false

    var linkedParticipants: [Participant] {
        (project.participants as? Set<Participant>)?.sorted {
            $0.researchID < $1.researchID
        } ?? []
    }

    var body: some View {
        Form {
            // MARK: - Project Info
            Section("Project Info") {
                if isEditing {
                    TextField("Project Name", text: $editedName)
                    TextField("Project ID", text: $editedID)
                    ColorPicker("Project Color", selection: $editedColor, supportsOpacity: false)
                } else {
                    LabeledContent("Name", value: project.projectName ?? "Unnamed")
                    LabeledContent("ID", value: project.projectID ?? "—")
                    LabeledContent("UUID", value: project.projectUUID?.uuidString ?? "—")
                }
                
                if project.projectName == "Pentoxifylline" {
                    PentoxifyllineSummarySection(participants: linkedParticipants)
                }
            }
            
          
            
            // MARK: - Participants
            Section {
                if linkedParticipants.isEmpty {
                    Text("No participants linked")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(linkedParticipants) { participant in
                        NavigationLink(destination: destinationView(for: participant)) {
                            HStack(spacing: 12) {
                                Image(systemName: participant.species?.lowercased() == "human" ? "person.fill" : "pawprint.fill")
                                    .foregroundStyle(.tint)
                                    .frame(width: 28)
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 6) {
                                        Text(String(format: "ID: %03d", participant.researchID))
                                            .font(.headline)
                                        let first = participant.relParHum?.firstName ?? ""
                                        let last = participant.relParHum?.surname ?? ""
                                        let name = "\(first) \(last)".trimmingCharacters(in: .whitespaces)
                                        if !name.isEmpty {
                                            Text("·")
                                                .foregroundStyle(.secondary)
                                            Text(name)
                                                .font(.headline)
                                        }
                                    }
                                    HStack(spacing: 6) {
                                        Text(participant.species ?? "Unknown")
                                        Text("·")
                                        Text(participant.sex ?? "Unknown")
                                    }
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .onDelete(perform: unlinkParticipants)
                }
            } header: {
                HStack {
                    Text("Participants (\(linkedParticipants.count))")
                    Spacer()
                    Menu {
                        Button {
                            showingAddNewParticipant = true
                        } label: {
                            Label("New Participant", systemImage: "person.badge.plus")
                        }
                        Button {
                            showingLinkParticipant = true
                        } label: {
                            Label("Link Existing", systemImage: "person.2.badge.plus")
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(.tint)
                    }
                }
            }
        }
        .navigationTitle(project.projectName ?? "Project")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(isEditing ? "Done" : "Edit") {
                    if isEditing { saveChanges() }
                    else { enterEditMode() }
                }
            }
        }
        .sheet(isPresented: $showingAddNewParticipant) {
            AddParticipantView(project: project)
        }
        .sheet(isPresented: $showingLinkParticipant) {
            LinkParticipantView(project: project)
        }
    }

    // MARK: - Router
    @ViewBuilder
    private func destinationView(for participant: Participant) -> some View {
        switch project.projectName {
        case "Melody Valve UK":
            MelodyValveUKView(participant: participant, project: project)
        case "Pentoxifylline":
            PentoxifyllineRatView(participant: participant)
        default:
            ParticipantDetailView(participant: participant)
        }
    }

    // MARK: - Private Functions
    private func enterEditMode() {
        editedName = project.projectName ?? ""
        editedID = project.projectID ?? ""
        editedColor = Color(hex: project.colorHex ?? "8E8E93")
        isEditing = true
    }

    private func saveChanges() {
        project.projectName = editedName.trimmingCharacters(in: .whitespaces)
        project.projectID = editedID.trimmingCharacters(in: .whitespaces)
        project.colorHex = editedColor.toHex()
        try? viewContext.save()
        isEditing = false
    }

    private func unlinkParticipants(at offsets: IndexSet) {
        offsets.map { linkedParticipants[$0] }.forEach {
            project.removeFromParticipants($0)
        }
        try? viewContext.save()
    }
}

