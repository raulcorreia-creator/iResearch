//
//  AllHumanSubjectsView.swift
//  iResearch
//
//  Created by Raul Correia on 08/07/2026.
//

import SwiftUI
import CoreData

struct AllHumanSubjectsView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Participant.researchID, ascending: true)],
        predicate: NSPredicate(format: "relParHum != nil"),
        animation: .default
    ) private var humanParticipants: FetchedResults<Participant>

    @State private var searchText = ""


    var filteredParticipants: [Participant] {
        if searchText.isEmpty {
            return Array(humanParticipants)
        }
        return humanParticipants.filter {
            String($0.researchID).contains(searchText) ||
            ($0.relParHum?.firstName?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.relParHum?.surname?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var body: some View {
        List {
            ForEach(filteredParticipants) { participant in
                NavigationLink(destination: HumanSubjectDetailView(participant: participant)) {
                    HumanSubjectRowView(participant: participant)
                }

            }
        }
        .searchable(text: $searchText, prompt: "Search by ID, first or last name")
        .navigationTitle("Human Subjects")
        .overlay {
            if humanParticipants.isEmpty {
                ContentUnavailableView(
                    "No Human Subjects",
                    systemImage: "person.fill.checkmark",
                    description: Text("Link a HumanSubject record to a participant to see them here")
                )
            }
        }
    }

    // MARK: - Row View
    struct HumanSubjectRowView: View {
        let participant: Participant

        var displayName: String {
            let first = participant.relParHum?.firstName ?? ""
            let last = participant.relParHum?.surname ?? ""
            let full = "\(first) \(last)".trimmingCharacters(in: .whitespaces)
            return full.isEmpty ? "Unnamed" : full
        }

        var body: some View {
            HStack(spacing: 12) {
                Image(systemName: "person.fill")
                    .foregroundStyle(.tint)
                    .frame(width: 30)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("ID: \(String(format: "%03d", participant.researchID))")
                            .font(.headline)
                        Text("·")
                            .foregroundStyle(.secondary)
                        Text(displayName)
                            .font(.headline)
                    }
                    HStack(spacing: 8) {
                        Text(participant.sex ?? "Unknown sex")
                        if let dob = participant.relParHum?.dateOfBirth {
                            Text("·")
                            Text(dob.formatted(date: .abbreviated, time: .omitted))
                        }
                        if let weight = participant.relParHum?.weight, weight > 0 {
                            Text("·")
                            Text("\(weight, specifier: "%.1f") kg")
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
    }


}
