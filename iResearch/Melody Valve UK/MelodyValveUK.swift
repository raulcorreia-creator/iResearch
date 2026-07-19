//
//  MelodyValveUKView.swift
//  iResearch
//
//  Created by Raul Correia on 11/07/2026.
//

import SwiftUI
import CoreData

struct MelodyValveUKView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var participant: Participant
    @ObservedObject var project: Project

    @State private var record: MelodyValveUK?
    @State private var isEditing = false

    // Edit states
    @State private var editedPrimaryCondition: String = ""
    @State private var editedAVSDType: String = ""
    @State private var editedMVRIndication: String = ""

    let primaryConditions = ["AVSD", "Parachute MV", "Congenital MV", "Shone"]
    let avsdTypes = ["Complete", "Partial", "Intermediate"]
    let mvrIndications = ["MR", "MS", "MR and MS"]

    var isAVSD: Bool {
        (record?.primaryCondition ?? editedPrimaryCondition) == "AVSD"
    }

    var body: some View {
        Form {
            // MARK: - Participant Summary
            Section("Participant") {
                LabeledContent("Research ID") {
                    Text(String(format: "%03d", participant.researchID))
                        .foregroundStyle(.secondary)
                }
                let first = participant.relParHum?.firstName ?? ""
                let last = participant.relParHum?.surname ?? ""
                let fullName = "\(first) \(last)".trimmingCharacters(in: .whitespaces)
                if !fullName.isEmpty {
                    LabeledContent("Name") {
                        Text(fullName)
                            .foregroundStyle(.secondary)
                    }
                }
                LabeledContent("Study ID") {
                    Text(String(format: "MVU%03d", record?.projID ?? 0))
                        .foregroundStyle(.secondary)
                }
                LabeledContent("Sex", value: participant.sex ?? "Unknown")
            }



            // MARK: - Primary Condition
            Section("Primary Condition") {
                if isEditing {
                    Picker("Primary Condition", selection: $editedPrimaryCondition) {
                        Text("Select...").tag("")
                        ForEach(primaryConditions, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                } else {
                    LabeledContent("Primary Condition",
                                   value: record?.primaryCondition ?? "Not recorded")
                }
            }

            // MARK: - AVSD
            if isEditing ? editedPrimaryCondition == "AVSD" : record?.primaryCondition == "AVSD" {
                Section("AVSD") {
                    if isEditing {
                        Picker("AVSD Type", selection: $editedAVSDType) {
                            Text("Select...").tag("")
                            ForEach(avsdTypes, id: \.self) { Text($0).tag($0) }
                        }
                        .pickerStyle(.menu)
                    } else {
                        LabeledContent("AVSD Type",
                                       value: record?.avsdType ?? "Not recorded")
                    }
                }
            }

            // MARK: - MVR Indication
            Section("MVR Indication") {
                if isEditing {
                    Picker("MVR Indication", selection: $editedMVRIndication) {
                        Text("Select...").tag("")
                        ForEach(mvrIndications, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                } else {
                    LabeledContent("MVR Indication",
                                   value: record?.mvrIndication ?? "Not recorded")
                }
            }

            // MARK: - Record
            Section("Record") {
                if let timestamp = record?.timestamp {
                    LabeledContent("Created") {
                        Text(timestamp, style: .date)
                            .foregroundStyle(.secondary)
                    }
                }
                if let uuid = record?.mvukUUID {
                    LabeledContent("UUID") {
                        Text(uuid.uuidString)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
        .navigationTitle("Melody Valve UK")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(isEditing ? "Done" : "Edit") {
                    if isEditing { saveChanges() }
                    else { enterEditMode() }
                }
            }
        }
        .task {
            loadOrCreateRecord()
        }
    }

    // MARK: - Load or Create
    private func loadOrCreateRecord() {
        let fetchRequest: NSFetchRequest<MelodyValveUK> = MelodyValveUK.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "relMVUKParticipant == %@ AND relMVUKProject == %@",
            participant, project
        )
        fetchRequest.fetchLimit = 1

        if let existing = try? viewContext.fetch(fetchRequest).first {
            record = existing
        } else {
            // Find highest existing projID in this project
            let allFetch: NSFetchRequest<MelodyValveUK> = MelodyValveUK.fetchRequest()
            allFetch.predicate = NSPredicate(format: "relMVUKProject == %@", project)
            let existing = (try? viewContext.fetch(allFetch)) ?? []
            let nextID = Int32((existing.map { $0.projID }.max() ?? 0) + 1)

            let newRecord = MelodyValveUK(context: viewContext)
            newRecord.mvukUUID = UUID()
            newRecord.timestamp = Date()
            newRecord.projID = nextID
            newRecord.relMVUKParticipant = participant
            newRecord.relMVUKProject = project
            try? viewContext.save()
            record = newRecord
        }
    }


    // MARK: - Edit Functions
    private func enterEditMode() {
        editedPrimaryCondition = record?.primaryCondition ?? ""
        editedAVSDType = record?.avsdType ?? ""
        editedMVRIndication = record?.mvrIndication ?? ""
        isEditing = true
    }

    private func saveChanges() {
        record?.primaryCondition = editedPrimaryCondition.isEmpty ? nil : editedPrimaryCondition
        record?.avsdType = editedPrimaryCondition == "AVSD" ? (editedAVSDType.isEmpty ? nil : editedAVSDType) : nil
        record?.mvrIndication = editedMVRIndication.isEmpty ? nil : editedMVRIndication
        try? viewContext.save()
        isEditing = false
    }
}
