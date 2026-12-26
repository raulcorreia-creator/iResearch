//
//  RatDetailView.swift
//  iResearch
//

import SwiftUI
import CoreData

struct RatDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var participant: Participant

    // Optional-String bridge for TextFields
    private func binding(for keyPath: ReferenceWritableKeyPath<Rats, String?>, on rat: Rats) -> Binding<String> {
        Binding(
            get: { rat[keyPath: keyPath] ?? "" },
            set: { rat[keyPath: keyPath] = $0.isEmpty ? nil : $0 }
        )
    }

    private func weightBinding(for rat: Rats) -> Binding<Double> {
        Binding(
            get: { rat.bodyWeight?.doubleValue ?? 0 },
            set: { rat.bodyWeight = NSDecimalNumber(value: $0) }
        )
    }

    var body: some View {
        Group {
            if let rat = participant.relParRat {
                Form {
                    Section("Identification") {
                        LabeledContent("Research ID", value: String(format: "%03d", participant.researchID))
                        LabeledContent("Rat ID", value: String(format: "R%03d", rat.ratID))
                        TextField("Lab ID", text: binding(for: \.labID, on: rat))
                    }

                    Section("Details") {
                        TextField("Strain / subspecies", text: binding(for: \.subspecies, on: rat))
                        LabeledContent("Sex", value: participant.sex ?? "Unknown")
                        HStack {
                            Text("Body weight")
                            Spacer()
                            TextField("g", value: weightBinding(for: rat), format: .number.precision(.fractionLength(0...1)))
                                .multilineTextAlignment(.trailing)
                                .frame(maxWidth: 100)
                            Text("g").foregroundStyle(.secondary)
                        }
                    }

                    if let ts = rat.timestamp {
                        Section("Record") {
                            LabeledContent("Created", value: ts.formatted(date: .abbreviated, time: .shortened))
                        }
                    }
                }
                .formStyle(.grouped)
                .navigationTitle(rat.labID?.isEmpty == false ? rat.labID! : "Rat \(String(format: "R%03d", rat.ratID))")
                .onDisappear { save() }
            } else {
                ContentUnavailableView("No Rat Record", systemImage: "pawprint")
            }
        }
    }

    private func save() {
        guard viewContext.hasChanges else { return }
        do { try viewContext.save() }
        catch { print("Rat save error: \(error)") }
    }
}
