//
//  AllRatsView.swift
//  iResearch
//

import SwiftUI
import CoreData

struct AllRatsView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Participant.researchID, ascending: true)],
        predicate: NSPredicate(format: "relParRat != nil"),
        animation: .default
    ) private var ratParticipants: FetchedResults<Participant>

    @State private var searchText = ""

    var filteredParticipants: [Participant] {
        if searchText.isEmpty {
            return Array(ratParticipants)
        }
        return ratParticipants.filter {
            String($0.researchID).contains(searchText) ||
            ($0.relParRat?.labID?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            ($0.relParRat?.subspecies?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            String($0.relParRat?.ratID ?? 0).contains(searchText)
        }
    }

    var body: some View {
        List {
            ForEach(filteredParticipants) { participant in
                // Swap in your RatDetailView once it exists
                NavigationLink(destination: RatDetailView(participant: participant)) {
                    RatRowView(participant: participant)
                }
            }
        }
    
        .searchable(text: $searchText, prompt: "Search by ID, lab ID or strain")
        .navigationTitle("Rats")
        .overlay {
            if ratParticipants.isEmpty {
                ContentUnavailableView(
                    "No Rats",
                    systemImage: "pawprint",
                    description: Text("Link a Rats record to a participant to see it here")
                )
            }
        }
    }

    // MARK: - Row View
    struct RatRowView: View {
        let participant: Participant

        var labIDText: String {
            let id = participant.relParRat?.labID ?? ""
            return id.isEmpty ? "No lab ID" : id
        }

        var body: some View {
            HStack(spacing: 12) {
                Image(systemName: "pawprint.fill")
                    .foregroundStyle(.tint)
                    .frame(width: 30)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("ID: \(String(format: "%03d", participant.researchID))")
                            .font(.headline)
                        Text("·")
                            .foregroundStyle(.secondary)
                        Text(labIDText)
                            .font(.headline)
                    }
                    HStack(spacing: 8) {
                        Text(participant.sex ?? "Unknown sex")
                        if let strain = participant.relParRat?.subspecies, !strain.isEmpty {
                            Text("·")
                            Text(strain)
                        }
                        if let weight = participant.relParRat?.bodyWeight?.doubleValue, weight > 0 {
                            Text("·")
                            Text("\(weight, specifier: "%.0f") g")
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
