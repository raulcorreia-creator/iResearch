//
//  LinkParticipantView.swift
//  iResearch
//
//  Created by Raul Correia on 11/06/2026.
//

import SwiftUI
import CoreData

struct LinkParticipantView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    let project: Project

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Participant.researchID, ascending: true)]
    ) private var allParticipants: FetchedResults<Participant>

    @State private var searchText = ""

    var unlinkParticipants: [Participant] {
        let linked = project.participants as? Set<Participant> ?? []
        let unlinked = allParticipants.filter { !linked.contains($0) }
        if searchText.isEmpty { return unlinked }
        return unlinked.filter {
            String($0.researchID).contains(searchText) ||
            ($0.species?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.subspecies?.localizedCaseInsensitiveContains(searchText) ?? false)

        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(unlinkParticipants) { participant in
                    Button {
                        link(participant)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: participant.species?.lowercased() == "human" ? "person.fill" : "pawprint.fill")
                                .foregroundStyle(.tint)
                                .frame(width: 28)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(String(format: "ID: %03d", participant.researchID))
                                    .font(.headline)
                                HStack(spacing: 6) {
                                    Text(participant.species ?? "Unknown")
                                    if let sub = participant.subspecies, !sub.isEmpty {
                                        Text("·")
                                        Text(sub)
                                    }
                                    Text("·")
                                    Text(participant.sex ?? "Unknown")
                                }
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .tint(.primary)
                }
            }
            .searchable(text: $searchText, prompt: "Search participants")
            .navigationTitle("Link Participant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func link(_ participant: Participant) {
        project.addToParticipants(participant)
        try? viewContext.save()
        dismiss()
    }
}
