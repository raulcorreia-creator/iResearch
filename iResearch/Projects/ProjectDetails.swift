//
//  ProjectDetails.swift
//  iResearch
//

import SwiftUI
import CoreData

// MARK: - Dashboard

struct ProjectDetailView: View {
    @ObservedObject var project: Project
    @State private var showingEdit = false

    private var participants: [Participant] { project.sortedParticipants }
    private var accent: Color { Color(hex: project.colorHex ?? "8E8E93") }

    var body: some View {
        List {
            // MARK: Header and tiles
            Section {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(accent)
                            .frame(width: 12, height: 12)
                        Text("Project \(project.projectID ?? "—")")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
                        StatTile(title: "Participants", value: participants.count, symbol: "person.3.fill", color: accent)
                        ForEach(speciesCounts, id: \.name) { item in
                            StatTile(
                                title: item.name,
                                value: item.count,
                                symbol: item.name.lowercased() == "human" ? "person.fill" : "pawprint.fill",
                                color: accent
                            )
                        }
                    }
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            if !participants.isEmpty {
                Section("Sex") {
                    ForEach(["Male", "Female", "Unknown"], id: \.self) { sex in
                        LabeledContent(sex, value: "\(count(sex: sex))")
                    }
                }

                if let latest = participants.compactMap(\.timestamp).max() {
                    Section("Activity") {
                        LabeledContent("Last participant added") {
                            Text(latest, style: .date)
                        }
                    }
                }
            }

            // MARK: Project-specific summaries
            if project.projectName == "Pentoxifylline" {
                PentoxifyllineSummarySection(participants: participants)
            }

            Section {
                NavigationLink {
                    ProjectParticipantsView(project: project)
                } label: {
                    Label("All participants (\(participants.count))", systemImage: "list.bullet")
                }
            }
        }
        .navigationTitle(project.projectName ?? "Project")
        .navigationBarTitleDisplayMode(.large)
        .sidebar(.detailOnly)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") { showingEdit = true }
            }
        }
        .sheet(isPresented: $showingEdit) {
            EditProjectView(project: project)
        }
    }

    private var speciesCounts: [(name: String, count: Int)] {
        Dictionary(grouping: participants) { $0.species ?? "Unknown" }
            .map { (name: $0.key, count: $0.value.count) }
            .sorted { $0.name < $1.name }
    }

    private func count(sex: String) -> Int {
        participants.filter {
            let value = $0.sex ?? "Unknown"
            // Anything that is not Male or Female counts as Unknown.
            return sex == "Unknown" ? value != "Male" && value != "Female" : value == sex
        }.count
    }
}

private struct StatTile: View {
    let title: String
    let value: Int
    let symbol: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .foregroundStyle(color)
            Text("\(value)")
                .font(.largeTitle.bold())
                .monospacedDigit()
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Participant list

struct ProjectParticipantsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var project: Project

    @State private var showingAddNewParticipant = false
    @State private var showingLinkParticipant = false

    private var participants: [Participant] { project.sortedParticipants }

    var body: some View {
        List {
            if participants.isEmpty {
                Text("No participants linked")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(participants) { participant in
                    NavigationLink(destination: destinationView(for: participant)) {
                        row(for: participant)
                    }
                }
                .onDelete(perform: unlinkParticipants)
            }
        }
        .navigationTitle("Participants")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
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
                    Label("Add", systemImage: "plus")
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

    private func row(for participant: Participant) -> some View {
        let first = participant.relParHum?.firstName ?? ""
        let last = participant.relParHum?.surname ?? ""
        let name = "\(first) \(last)".trimmingCharacters(in: .whitespaces)
        let number = String(format: "ID: %03d", participant.researchID)

        return HStack(spacing: 12) {
            Image(systemName: participant.species?.lowercased() == "human" ? "person.fill" : "pawprint.fill")
                .foregroundStyle(.tint)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 3) {
                Text(name.isEmpty ? number : "\(number) · \(name)")
                    .font(.headline)
                Text("\(participant.species ?? "Unknown") · \(participant.sex ?? "Unknown")")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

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

    private func unlinkParticipants(at offsets: IndexSet) {
        offsets.map { participants[$0] }.forEach {
            project.removeFromParticipants($0)
        }
        try? viewContext.save()
    }
}

// MARK: - Edit sheet

private struct EditProjectView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var project: Project

    @State private var name = ""
    @State private var projectID = ""
    @State private var color: Color = .blue

    var body: some View {
        NavigationStack {
            Form {
                TextField("Project Name", text: $name)
                TextField("Project ID", text: $projectID)
                ColorPicker("Project Color", selection: $color, supportsOpacity: false)
                LabeledContent("UUID", value: project.projectUUID?.uuidString ?? "—")
            }
            .navigationTitle("Edit Project")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                }
            }
            .onAppear {
                name = project.projectName ?? ""
                projectID = project.projectID ?? ""
                color = Color(hex: project.colorHex ?? "8E8E93")
            }
        }
    }

    private func save() {
        project.projectName = name.trimmingCharacters(in: .whitespaces)
        project.projectID = projectID.trimmingCharacters(in: .whitespaces)
        project.colorHex = color.toHex()
        try? viewContext.save()
        dismiss()
    }
}

// MARK: - Helpers

extension Project {
    var sortedParticipants: [Participant] {
        (participants as? Set<Participant>)?.sorted { $0.researchID < $1.researchID } ?? []
    }
}
