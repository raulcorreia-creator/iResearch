//
//  AllParticipantsView.swift
//  iResearch
//
//  Created by Raul Correia on 11/06/2026.
//

import SwiftUI
import CoreData

struct AllParticipantsView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Participant.researchID, ascending: true)],
        animation: .default
    ) private var participants: FetchedResults<Participant>

    @State private var searchText = ""
    @State private var showingAddSheet = false

    var filteredParticipants: [Participant] {
        if searchText.isEmpty {
            return Array(participants)
        }
        return participants.filter {
            String($0.researchID).contains(searchText) ||
            ($0.species?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.sex?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.subspecies?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.relParHum?.firstName?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.relParHum?.surname?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }


    var body: some View {
        List {
            ForEach(filteredParticipants) { participant in
                NavigationLink(destination: ParticipantDetailView(participant: participant)) {
                    ParticipantRowView(participant: participant)
                }
            }
            .onDelete(perform: deleteParticipants)
        }
        .searchable(text: $searchText, prompt: "Search by ID, species, subspecies or sex")
        .navigationTitle("Participants")
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                EditButton()
                Button {
                    showingAddSheet = true
                } label: {
                    Image(systemName: "person.badge.plus")
                }
            }
        }

        .sheet(isPresented: $showingAddSheet) {
            AddParticipantView()
        }
    }

    private func deleteParticipants(at offsets: IndexSet) {
        offsets.map { filteredParticipants[$0] }.forEach(viewContext.delete)
        try? viewContext.save()
    }
    // MARK: - Row View
    struct ParticipantRowView: View {
        let participant: Participant

        var speciesIcon: String {
            switch participant.species?.lowercased() {
            case "human": return "person.fill"
            case "rat", "mouse": return "pawprint.fill"
            default: return "questionmark.circle.fill"
            }
        }

        var displayName: String? {
            guard let first = participant.relParHum?.firstName,
                  let last = participant.relParHum?.surname,
                  !first.isEmpty || !last.isEmpty else { return nil }
            return "\(first) \(last)".trimmingCharacters(in: .whitespaces)
        }

        var body: some View {
            HStack(spacing: 12) {
                Image(systemName: speciesIcon)
                    .foregroundStyle(.tint)
                    .frame(width: 30)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("ID: \(String(format: "%03d", participant.researchID))")
                            .font(.headline)
                        if let name = displayName {
                            Text("·")
                                .foregroundStyle(.secondary)
                            Text(name)
                                .font(.headline)
                        }
                    }
                    HStack(spacing: 8) {
                        Text(participant.species ?? "Unknown species")
                        if let sub = participant.subspecies, !sub.isEmpty {
                            Text("·")
                            Text(sub)
                        }
                        Text("·")
                        Text(participant.sex ?? "Unknown sex")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
    }



}
