//
//  HumanSubjectDetailView.swift
//  iResearch
//
//  Created by Raul Correia on 08/07/2026.
//

import SwiftUI
import CoreData

struct HumanSubjectDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var participant: Participant

    @State private var isEditing = false

    // Participant fields
    @State private var editedSex: String = ""

    // HumanSubject fields
    @State private var editedFirstName: String = ""
    @State private var editedMidName: String = ""
    @State private var editedSurname: String = ""
    @State private var editedDateOfBirth: Date = Date()
    @State private var editedWeight: Double = 0.0
    @State private var editedHeight: Double = 0.0
    @State private var hasDOB: Bool = false

    let sexOptions = ["Male", "Female", "Unknown"]

    var humanSubject: HumanSubject? {
        participant.relParHum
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
                    Picker("Sex", selection: $editedSex) {
                        ForEach(sexOptions, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.segmented)
                } else {
                    LabeledContent("Sex", value: participant.sex ?? "Unknown")
                }
            }

            // MARK: - Personal Details
            Section("Personal Details") {
                if isEditing {
                    TextField("First Name", text: $editedFirstName)
                    TextField("Middle Name", text: $editedMidName)
                    TextField("Surname", text: $editedSurname)
                } else {
                    LabeledContent("First Name", value: humanSubject?.firstName ?? "—")
                    if let mid = humanSubject?.midName, !mid.isEmpty {
                        LabeledContent("Middle Name", value: mid)
                    }
                    LabeledContent("Surname", value: humanSubject?.surname ?? "—")
                }
            }

            // MARK: - Date of Birth
            Section("Date of Birth") {
                if isEditing {
                    Toggle("Set Date of Birth", isOn: $hasDOB)
                    if hasDOB {
                        DatePicker("Date of Birth",
                                   selection: $editedDateOfBirth,
                                   displayedComponents: .date)
                    }
                } else {
                    if let dob = humanSubject?.dateOfBirth {
                        LabeledContent("Date of Birth") {
                            Text(dob.formatted(date: .long, time: .omitted))
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Text("Not recorded")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // MARK: - Measurements
            Section("Measurements") {
                if isEditing {
                    HStack {
                        Text("Weight (kg)")
                        Spacer()
                        TextField("0.0", value: $editedWeight, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    HStack {
                        Text("Height (cm)")
                        Spacer()
                        TextField("0.0", value: $editedHeight, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                } else {
                    LabeledContent("Weight") {
                        Text(humanSubject?.weight == 0 ? "—" : "\(humanSubject?.weight ?? 0, specifier: "%.1f") kg")
                            .foregroundStyle(.secondary)
                    }
                    LabeledContent("Height") {
                        Text(humanSubject?.height == 0 ? "—" : "\(humanSubject?.height ?? 0, specifier: "%.1f") cm")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // MARK: - Record
            Section("Record") {
                if let timestamp = participant.timestamp {
                    LabeledContent("Added") {
                        Text(timestamp, style: .date)
                            .foregroundStyle(.secondary)
                    }
                }
                if let uuid = participant.participantUUID {
                    LabeledContent("Participant UUID") {
                        Text(uuid.uuidString)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
                if let humanUUID = humanSubject?.humanUUID {
                    LabeledContent("Subject UUID") {
                        Text(humanUUID.uuidString)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }

        }
        .navigationTitle(fullName)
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

    // MARK: - Computed Title
    var fullName: String {
        let first = humanSubject?.firstName ?? ""
        let last = humanSubject?.surname ?? ""
        if first.isEmpty && last.isEmpty {
            return "Participant \(String(format: "%03d", participant.researchID))"
        }
        return "\(first) \(last)".trimmingCharacters(in: .whitespaces)
    }

    // MARK: - Edit Functions
    private func enterEditMode() {
        editedSex = participant.sex ?? "Unknown"
        editedFirstName = humanSubject?.firstName ?? ""
        editedMidName = humanSubject?.midName ?? ""
        editedSurname = humanSubject?.surname ?? ""
        editedWeight = humanSubject?.weight ?? 0.0
        editedHeight = humanSubject?.height ?? 0.0
        if let dob = humanSubject?.dateOfBirth {
            editedDateOfBirth = dob
            hasDOB = true
        } else {
            hasDOB = false
        }
        isEditing = true
    }

    private func saveChanges() {
        participant.sex = editedSex
        humanSubject?.firstName = editedFirstName.isEmpty ? nil : editedFirstName
        humanSubject?.midName = editedMidName.isEmpty ? nil : editedMidName
        humanSubject?.surname = editedSurname.isEmpty ? nil : editedSurname
        humanSubject?.dateOfBirth = hasDOB ? editedDateOfBirth : nil
        humanSubject?.weight = editedWeight
        humanSubject?.height = editedHeight
        try? viewContext.save()
        isEditing = false
    }
}
