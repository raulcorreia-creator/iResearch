//
//  MelodyValveUKView.swift
//  iResearch
//
//  Created by Raul Correia on 11/07/2026.
//

import SwiftUI
import CoreData

// MARK: - Main View
struct MelodyValveUKView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var participant: Participant
    @ObservedObject var project: Project

    @State private var record: MelodyValveUK?
    @State private var selectedTab = 0

    var body: some View {
        VStack(spacing: 0) {
            Picker("Section", selection: $selectedTab) {
                Label("Info", systemImage: "person.text.rectangle").tag(0)
                Label("Operative", systemImage: "cross.case").tag(1)
                Label("Echo", systemImage: "waveform.path.ecg").tag(2)
                Label("Post-op", systemImage: "bandage").tag(3)
                Label("Reintervention", systemImage: "arrow.triangle.2.circlepath").tag(4)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)

            Divider()

            Group {
                switch selectedTab {
                case 0:
                    if let record {
                        MVUKInfoTab(record: record, project: project)
                    } else {
                        ProgressView()
                    }
                case 1:
                    if let record {
                        MVUKOperativeTab(record: record)
                    } else {
                        ProgressView()
                    }

                case 2:
                    if let record {
                        MVUKEchoTab(record: record)
                    } else {
                        ProgressView()
                    }
                case 3:
                    MVUKPostOpPlaceholder()
                case 4:
                    if let record {
                        MVUKReinterventionTab(record: record)
                    } else {
                        ProgressView()
                    }
                default:
                    EmptyView()
                }
            }
        }
        .navigationTitle("Melody Valve UK")
        .navigationBarTitleDisplayMode(.inline)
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
}

// MARK: - Info Tab
struct MVUKInfoTab: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var record: MelodyValveUK
    let project: Project

    @State private var isEditing = false
    @State private var editedPrimaryCondition = ""
    @State private var editedAVSDType = ""
    @State private var editedVentricleBalance = ""
    @State private var editedMVRIndication = ""
    @State private var editedHospital = ""
    @State private var editedHospitalNumber = ""

    @State private var showingAddHospital = false
    @State private var showingDuplicateAlert = false
    @State private var newHospitalName = ""

    @AppStorage("mvukHospitalList") private var hospitalListData: String = ""

    var hospitalList: [String] {
        hospitalListData.split(separator: ",").map(String.init)
    }

    let primaryConditions = ["AVSD", "Parachute MV", "Congenital MV", "Shone"]
    let avsdTypes = ["Complete", "Partial", "Intermediate"]
    let ventricleBalanceOptions = ["Balanced", "Unbalanced"]
    let mvrIndications = ["MR", "MS", "MR and MS"]

    var isAVSD: Bool {
        isEditing ? editedPrimaryCondition == "AVSD" : record.primaryCondition == "AVSD"
    }

    var body: some View {
        Form {
            // MARK: Participant Summary
            Section("Participant") {
                LabeledContent("Research ID") {
                    Text(String(format: "%03d", record.relMVUKParticipant?.researchID ?? 0))
                        .foregroundStyle(.secondary)
                }
                let first = record.relMVUKParticipant?.relParHum?.firstName ?? ""
                let last = record.relMVUKParticipant?.relParHum?.surname ?? ""
                let fullName = "\(first) \(last)".trimmingCharacters(in: .whitespaces)
                if !fullName.isEmpty {
                    LabeledContent("Name") {
                        Text(fullName).foregroundStyle(.secondary)
                    }
                }
                LabeledContent("Study ID") {
                    Text(String(format: "MVU%03d", record.projID))
                        .foregroundStyle(.secondary)
                }
                LabeledContent("Sex", value: record.relMVUKParticipant?.sex ?? "Unknown")
                if let dob = record.relMVUKParticipant?.relParHum?.dateOfBirth{
                    LabeledContent("Date of Birth") {
                        Text(dob, style: .date) .foregroundStyle(.secondary)
                    }
                }
            }
            // MARK: Hospital
            Section("Hospital") {
                if isEditing {
                    if hospitalList.isEmpty {
                        Text("No hospitals added yet")
                            .foregroundStyle(.secondary)
                    } else {
                        Picker("Hospital", selection: $editedHospital) {
                            Text("Select...").tag("")
                            ForEach(hospitalList, id: \.self) { Text($0).tag($0) }
                        }
                        .pickerStyle(.menu)
                    }
                    Button {
                        showingAddHospital = true
                    } label: {
                        Label("Add new hospital", systemImage: "plus.circle")
                    }
                    TextField("Hospital Number", text: $editedHospitalNumber)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                } else {
                    LabeledContent("Hospital", value: record.hospital ?? "Not recorded")
                    LabeledContent("Hospital Number", value: record.hospitalNumber ?? "Not recorded")
                }
            }

            // MARK: Primary Condition
            Section("Primary Condition") {
                if isEditing {
                    Picker("Primary Condition", selection: $editedPrimaryCondition) {
                        Text("Select...").tag("")
                        ForEach(primaryConditions, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                } else {
                    LabeledContent("Primary Condition",
                                   value: record.primaryCondition ?? "Not recorded")
                }
            }

            // MARK: AVSD (only shown when relevant)
            if isAVSD {
                Section("AVSD") {
                    if isEditing {
                        Picker("AVSD Type", selection: $editedAVSDType) {
                            Text("Select...").tag("")
                            ForEach(avsdTypes, id: \.self) { Text($0).tag($0) }
                        }
                        .pickerStyle(.menu)
                        Picker("Ventricle Balance", selection: $editedVentricleBalance) {
                            Text("Select...").tag("")
                            ForEach(ventricleBalanceOptions, id: \.self) { Text($0).tag($0) }
                        }
                        .pickerStyle(.menu)
                    } else {
                        LabeledContent("AVSD Type",
                                       value: record.avsdType ?? "Not recorded")
                        LabeledContent("Ventricle Balance",
                                       value: record.ventricleBalance ?? "Not recorded")
                    }
                }
            }

            // MARK: MVR Indication
            Section("MVR Indication") {
                if isEditing {
                    Picker("MVR Indication", selection: $editedMVRIndication) {
                        Text("Select...").tag("")
                        ForEach(mvrIndications, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                } else {
                    LabeledContent("MVR Indication",
                                   value: record.mvrIndication ?? "Not recorded")
                }
            }

            // MARK: Record
            Section("Record") {
                if let timestamp = record.timestamp {
                    LabeledContent("Created") {
                        Text(timestamp, style: .date).foregroundStyle(.secondary)
                    }
                }
                if let uuid = record.mvukUUID {
                    LabeledContent("UUID") {
                        Text(uuid.uuidString)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(isEditing ? "Done" : "Edit") {
                    if isEditing { attemptSave() }
                    else { enterEditMode() }
                }
            }
        }
        .alert("New Hospital", isPresented: $showingAddHospital) {
            TextField("Hospital name", text: $newHospitalName)
            Button("Add") { addHospital() }
            Button("Cancel", role: .cancel) { newHospitalName = "" }
        } message: {
            Text("Enter the name of the hospital to add to the list.")
        }
        .alert("Duplicate Hospital Number", isPresented: $showingDuplicateAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("The hospital number \"\(editedHospitalNumber)\" is already assigned to another participant in this study. Please enter a unique number.")
        }
    }

    // MARK: - Helpers

    private func addHospital() {
        let trimmed = newHospitalName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !hospitalList.contains(trimmed) else {
            newHospitalName = ""
            return
        }
        hospitalListData += hospitalListData.isEmpty ? trimmed : ",\(trimmed)"
        editedHospital = trimmed
        newHospitalName = ""
    }

    private func enterEditMode() {
        editedPrimaryCondition = record.primaryCondition ?? ""
        editedAVSDType = record.avsdType ?? ""
        editedVentricleBalance = record.ventricleBalance ?? ""
        editedMVRIndication = record.mvrIndication ?? ""
        editedHospital = record.hospital ?? ""
        editedHospitalNumber = record.hospitalNumber ?? ""
        isEditing = true
    }

    private func attemptSave() {
        let trimmedNumber = editedHospitalNumber.trimmingCharacters(in: .whitespaces)

        // Only validate if a number was entered and it differs from the current value
        if !trimmedNumber.isEmpty, trimmedNumber != record.hospitalNumber {
            let fetchRequest: NSFetchRequest<MelodyValveUK> = MelodyValveUK.fetchRequest()
            fetchRequest.predicate = NSPredicate(
                format: "relMVUKProject == %@ AND hospitalNumber == %@ AND SELF != %@",
                project, trimmedNumber, record
            )
            fetchRequest.fetchLimit = 1
            let duplicates = (try? viewContext.fetch(fetchRequest)) ?? []
            if !duplicates.isEmpty {
                showingDuplicateAlert = true
                return
            }
        }

        saveChanges(hospitalNumber: trimmedNumber)
    }

    private func saveChanges(hospitalNumber: String) {
        record.primaryCondition = editedPrimaryCondition.isEmpty ? nil : editedPrimaryCondition
        if editedPrimaryCondition == "AVSD" {
            record.avsdType = editedAVSDType.isEmpty ? nil : editedAVSDType
            record.ventricleBalance = editedVentricleBalance.isEmpty ? nil : editedVentricleBalance
        } else {
            record.avsdType = nil
            record.ventricleBalance = nil
        }
        record.mvrIndication = editedMVRIndication.isEmpty ? nil : editedMVRIndication
        record.hospital = editedHospital.isEmpty ? nil : editedHospital
        record.hospitalNumber = hospitalNumber.isEmpty ? nil : hospitalNumber
        try? viewContext.save()
        isEditing = false
    }
}

// MARK: - Reintervention Tab
struct MVUKReinterventionTab: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var record: MelodyValveUK

    @State private var showingAddReintervention = false

    var reinterventions: [Reintervention] {
        let set = record.reinterventions as? Set<Reintervention> ?? []
        return set.sorted { ($0.date ?? .distantPast) < ($1.date ?? .distantPast) }
    }

    var body: some View {
        Form {
            Section {
                if reinterventions.isEmpty {
                    Text("No reinterventions recorded")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(reinterventions) { reintervention in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(reintervention.type ?? "Unknown")
                                    .font(.headline)
                                Spacer()
                                if let date = reintervention.date {
                                    Text(date, style: .date)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            if let indication = reintervention.indication, !indication.isEmpty {
                                Text("Indication: \(indication)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            if let notes = reintervention.notes, !notes.isEmpty {
                                Text(notes)
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete(perform: deleteReintervention)
                }
            } header: {
                HStack {
                    Text("Reinterventions (\(reinterventions.count))")
                    Spacer()
                    Button {
                        showingAddReintervention = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(.tint)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddReintervention) {
            AddReinterventionView(record: record)
        }
    }

    private func deleteReintervention(at offsets: IndexSet) {
        offsets.map { reinterventions[$0] }.forEach { viewContext.delete($0) }
        try? viewContext.save()
    }
}

struct MVUKOperativeTab: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var record: MelodyValveUK

    @State private var isEditing = false
    @State private var showingAddOperation = false

    // Pre-op edit states
    @State private var editedPreopVentilation = false
    @State private var editedPreopECMO = false
    @State private var editedPreopPAH = false

    // Operative edit states
    @State private var editedDateOfSurgery: Date = Date()
    @State private var hasSurgeryDate = false
    @State private var editedUrgency: String = ""
    @State private var editedSternotomyNumber: String = ""

    // Procedure detail edit states
    @State private var editedValveName: String = ""
    @State private var editedValveSize: String = ""
    @State private var editedDilatedSize: String = ""
    @State private var editedFenestration = false
    @State private var editedBypassTime: String = ""
    @State private var editedCrossclampTime: String = ""

    let urgencyOptions = ["Elective", "Urgent", "Emergency"]
 
    var operations: [Operation] {
        let set = record.operations as? Set<Operation> ?? []
        return set.sorted {
            ($0.timestamp ?? .distantPast) < ($1.timestamp ?? .distantPast)
        }
    }

    // MARK: - Display Helpers

    var dateOfBirth: Date? {
        record.relMVUKParticipant?.relParHum?.dateOfBirth
    }

    var formattedAge: String {
        AgeCalculator.age(from: dateOfBirth, to: record.dateOfSurgery)
    }

    var body: some View {
        Form {
            // MARK: Pre-operative
            Section("Pre-operative") {
                if isEditing {
                    Toggle("Mechanical Ventilation", isOn: $editedPreopVentilation)
                    Toggle("ECMO", isOn: $editedPreopECMO)
                    Toggle("PAH", isOn: $editedPreopPAH)
                } else {
                    LabeledContent("Mechanical Ventilation",
                                   value: record.preopVentilation ? "Yes" : "No")
                    LabeledContent("ECMO",
                                   value: record.preopECMO ? "Yes" : "No")
                    LabeledContent("PAH",
                                   value: record.preopPAH ? "Yes" : "No")
                }
            }

            // MARK: Operative
            Section("Operative") {
                if isEditing {
                    Toggle("Date of Surgery recorded", isOn: $hasSurgeryDate)
                    if hasSurgeryDate {
                        DatePicker("Date of Surgery",
                                   selection: $editedDateOfSurgery,
                                   displayedComponents: .date)
                    }

                    if dateOfBirth != nil {
                        LabeledContent("Age at Surgery") {
                            Text(AgeCalculator.age(
                                from: dateOfBirth,
                                to: hasSurgeryDate ? editedDateOfSurgery : nil
                            ))
                            .foregroundStyle(.secondary)
                        }
                    } else {
                        LabeledContent("Age at Surgery",
                                       value: "Date of birth not recorded")
                            .foregroundStyle(.secondary)
                    }

                    Picker("Urgency", selection: $editedUrgency) {
                        Text("Select...").tag("")
                        ForEach(urgencyOptions, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    TextField("Sternotomy Number", text: $editedSternotomyNumber)
                        .keyboardType(.numberPad)

                } else {
                    if let date = record.dateOfSurgery {
                        LabeledContent("Date of Surgery") {
                            Text(date, style: .date)
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        LabeledContent("Date of Surgery", value: "Not recorded")
                    }

                    LabeledContent("Age at Surgery", value: formattedAge)

                    LabeledContent("Urgency",
                                   value: record.surgeryUrgency ?? "Not recorded")

                    LabeledContent("Sternotomy Number") {
                        Text(record.sternotomyNumber > 0
                             ? "\(record.sternotomyNumber)"
                             : "Not recorded")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // MARK: Operations (OPCS-coded procedures)
            Section {
                if operations.isEmpty {
                    Text("No operations recorded")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(operations) { operation in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(operation.name ?? "Unnamed procedure")
                                .font(.body)
                            if let code = operation.opcsCode, !code.isEmpty {
                                Text(code)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .onDelete(perform: deleteOperation)
                }
            } header: {
                HStack {
                    Text("Operations")
                    Spacer()
                    Button {
                        showingAddOperation = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(.tint)
                    }
                }
            }

            // MARK: Procedure Detail
            Section("Procedure Detail") {
                if isEditing {
                    TextField("Valve Name", text: $editedValveName)

                    TextField("Valve Size (mm)", text: $editedValveSize)
                        .keyboardType(.decimalPad)

                    TextField("Dilated Size (mm)", text: $editedDilatedSize)
                        .keyboardType(.decimalPad)

                    Toggle("Fenestration", isOn: $editedFenestration)

                    TextField("Bypass Time (min)", text: $editedBypassTime)
                        .keyboardType(.numberPad)

                    TextField("Crossclamp Time (min)", text: $editedCrossclampTime)
                        .keyboardType(.numberPad)

                } else {
                    LabeledContent("Valve Name",
                                   value: record.valveName ?? "Not recorded")
                    LabeledContent("Valve Size") {
                        Text(record.valveSize > 0
                             ? String(format: "%.1f mm", record.valveSize)
                             : "Not recorded")
                            .foregroundStyle(.secondary)
                    }
                    LabeledContent("Dilated Size") {
                        Text(record.dilatedSize > 0
                             ? String(format: "%.1f mm", record.dilatedSize)
                             : "Not recorded")
                            .foregroundStyle(.secondary)
                    }
                    LabeledContent("Fenestration",
                                   value: record.fenestration ? "Yes" : "No")
                    LabeledContent("Bypass Time") {
                        Text(record.bypassTime > 0
                             ? "\(record.bypassTime) min"
                             : "Not recorded")
                            .foregroundStyle(.secondary)
                    }
                    LabeledContent("Crossclamp Time") {
                        Text(record.crossclampTime > 0
                             ? "\(record.crossclampTime) min"
                             : "Not recorded")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(isEditing ? "Done" : "Edit") {
                    if isEditing { saveChanges() }
                    else { enterEditMode() }
                }
            }
        }
        .sheet(isPresented: $showingAddOperation) {
            AddOperationView(record: record)
        }
    }

    // MARK: - Functions

    private func deleteOperation(at offsets: IndexSet) {
        offsets.map { operations[$0] }.forEach { viewContext.delete($0) }
        try? viewContext.save()
    }

    private func enterEditMode() {
        editedPreopVentilation = record.preopVentilation
        editedPreopECMO = record.preopECMO
        editedPreopPAH = record.preopPAH

        if let date = record.dateOfSurgery {
            editedDateOfSurgery = date
            hasSurgeryDate = true
        } else {
            editedDateOfSurgery = Date()
            hasSurgeryDate = false
        }

        editedUrgency = record.surgeryUrgency ?? ""
        editedSternotomyNumber = record.sternotomyNumber > 0
            ? "\(record.sternotomyNumber)" : ""

        editedValveName = record.valveName ?? ""
        editedValveSize = record.valveSize > 0 ? String(record.valveSize) : ""
        editedDilatedSize = record.dilatedSize > 0 ? String(record.dilatedSize) : ""
        editedFenestration = record.fenestration
        editedBypassTime = record.bypassTime > 0 ? "\(record.bypassTime)" : ""
        editedCrossclampTime = record.crossclampTime > 0 ? "\(record.crossclampTime)" : ""

        isEditing = true
    }

    private func saveChanges() {
        record.preopVentilation = editedPreopVentilation
        record.preopECMO = editedPreopECMO
        record.preopPAH = editedPreopPAH
        record.dateOfSurgery = hasSurgeryDate ? editedDateOfSurgery : nil

        if let dob = dateOfBirth, hasSurgeryDate {
            let days = Calendar.current.dateComponents([.day], from: dob, to: editedDateOfSurgery).day ?? 0
            record.ageAtSurgeryDays = days >= 0 ? Int16(days) : 0
        } else {
            record.ageAtSurgeryDays = 0
        }

        record.surgeryUrgency = editedUrgency.isEmpty ? nil : editedUrgency
        record.sternotomyNumber = Int16(editedSternotomyNumber) ?? 0

        record.valveName = editedValveName.isEmpty ? nil : editedValveName
        record.valveSize = Double(editedValveSize) ?? 0
        record.dilatedSize = Double(editedDilatedSize) ?? 0
        record.fenestration = editedFenestration
        record.bypassTime = Int16(editedBypassTime) ?? 0
        record.crossclampTime = Int16(editedCrossclampTime) ?? 0

        try? viewContext.save()
        isEditing = false
    }
}

// MARK: - Add Operation Sheet
struct AddOperationView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    let record: MelodyValveUK

    @State private var name = ""
    @State private var opcsCode = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Procedure") {
                    TextField("Operation Name", text: $name)
                    TextField("OPCS Code", text: $opcsCode)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.characters)
                }
            }
            .navigationTitle("New Operation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let operation = Operation(context: viewContext)
        operation.operationUUID = UUID()
        operation.timestamp = Date()
        operation.name = name.trimmingCharacters(in: .whitespaces)
        operation.opcsCode = opcsCode.trimmingCharacters(in: .whitespaces).isEmpty
            ? nil : opcsCode.trimmingCharacters(in: .whitespaces)
        operation.relOperationMVUK = record
        try? viewContext.save()
        dismiss()
    }
}






// MARK: - Post-op Placeholder
struct MVUKPostOpPlaceholder: View {
    var body: some View {
        Form {
            Section {
                Text("Post-op fields coming soon")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Add Echo Sheet
struct AddEchoView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    let record: MelodyValveUK

    @State private var date = Date()
    @State private var type = "TTE"
    @State private var mvMeanGradient = ""
    @State private var mvPeakGradient = ""
    @State private var mvAnnulusSize = ""
    @State private var mrGrade = ""
    @State private var trGrade = ""
    @State private var trVelocity = ""
    @State private var ef = ""
    @State private var efDescriptive = ""
    @State private var rvFunction = ""
    @State private var lvotVelocity = ""
    @State private var notes = ""

    let echoTypes = ["TTE", "TOE"]
    let gradeOptions = ["None", "Trivial", "Mild", "Moderate", "Severe"]
    let efDescriptiveOptions = ["Normal", "Mildly reduced", "Moderately reduced", "Severely reduced"]
    let rvFunctionOptions = ["Normal", "Mildly reduced", "Moderately reduced", "Severely reduced"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Study Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    Picker("Type", selection: $type) {
                        ForEach(echoTypes, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Mitral Valve") {
                    TextField("MV Mean Gradient (mmHg)", text: $mvMeanGradient)
                        .keyboardType(.decimalPad)
                    TextField("MV Peak Gradient (mmHg)", text: $mvPeakGradient)
                        .keyboardType(.decimalPad)
                    TextField("MV Annulus Size (mm)", text: $mvAnnulusSize)
                        .keyboardType(.decimalPad)
                    Picker("MR Grade", selection: $mrGrade) {
                        Text("Select...").tag("")
                        ForEach(gradeOptions, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                }

                Section("Tricuspid Valve") {
                    Picker("TR Grade", selection: $trGrade) {
                        Text("Select...").tag("")
                        ForEach(gradeOptions, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                    TextField("TR Velocity (m/s)", text: $trVelocity)
                        .keyboardType(.decimalPad)
                }

                Section("Ventricular Function") {
                    Picker("EF Descriptive", selection: $efDescriptive) {
                        Text("Select...").tag("")
                        ForEach(efDescriptiveOptions, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                    TextField("EF (%)", text: $ef)
                        .keyboardType(.decimalPad)
                    Picker("RV Function", selection: $rvFunction) {
                        Text("Select...").tag("")
                        ForEach(rvFunctionOptions, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                    TextField("LVOT Velocity (m/s)", text: $lvotVelocity)
                        .keyboardType(.decimalPad)
                }

                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Echo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
        }
    }

    private func save() {
        let echo = Echo(context: viewContext)
        echo.echoUUID = UUID()
        echo.timestamp = Date()
        echo.date = date
        echo.type = type
        echo.mvMeanGradient = Double(mvMeanGradient) ?? 0
        echo.mvPeakGradient = Double(mvPeakGradient) ?? 0
        echo.mvAnnulusSize = Double(mvAnnulusSize) ?? 0
        echo.mrGrade = mrGrade.isEmpty ? nil : mrGrade
        echo.trGrade = trGrade.isEmpty ? nil : trGrade
        echo.trVelocity = Double(trVelocity) ?? 0
        echo.ef = Double(ef) ?? 0
        echo.efDescriptive = efDescriptive.isEmpty ? nil : efDescriptive
        echo.rvFunction = rvFunction.isEmpty ? nil : rvFunction
        echo.lvotVelocity = Double(lvotVelocity) ?? 0
        echo.notes = notes.isEmpty ? nil : notes
        echo.relEchoMVUK = record
        try? viewContext.save()
        dismiss()
    }
}

// MARK: - Add Reintervention Sheet
struct AddReinterventionView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    let record: MelodyValveUK
    
    @State private var date = Date()
    @State private var type = ""
    @State private var indication = ""
    @State private var notes = ""
    
    let reinterventionTypes = ["Balloon dilation", "Re-repair", "Replacement", "Other"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    Picker("Type", selection: $type) {
                        Text("Select...").tag("")
                        ForEach(reinterventionTypes, id: \.self) { Text($0).tag($0) }
                    }
                    .pickerStyle(.menu)
                    TextField("Indication", text: $indication)
                }
                
                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("New Reintervention")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(type.isEmpty)
                }
            }
        }
    }
    
    private func save() {
        let reintervention = Reintervention(context: viewContext)
        reintervention.reinterventionUUID = UUID()
        reintervention.timestamp = Date()
        reintervention.date = date
        reintervention.type = type
        reintervention.indication = indication.isEmpty ? nil : indication
        reintervention.notes = notes.isEmpty ? nil : notes
        reintervention.relReintervMVUK = record
        try? viewContext.save()
        dismiss()
    }
}
// MARK: - Age Calculator
enum AgeCalculator {
    /// Returns a formatted age string (years, months, days — zero components omitted)
    /// calculated from `dob` to `referenceDate`. Falls back to "—" if either is missing.
    static func age(from dob: Date?, to referenceDate: Date?) -> String {
        guard let dob, let referenceDate else { return "—" }
        guard dob <= referenceDate else { return "—" }

        let comps = Calendar.current.dateComponents([.year, .month, .day], from: dob, to: referenceDate)
        guard let years = comps.year, let months = comps.month, let days = comps.day else { return "—" }

        var parts: [String] = []
        if years > 0 { parts.append("\(years) \(years == 1 ? "year" : "years")") }
        if months > 0 { parts.append("\(months) \(months == 1 ? "month" : "months")") }
        if days > 0 || parts.isEmpty { parts.append("\(days) \(days == 1 ? "day" : "days")") }

        return parts.joined(separator: ", ")
    }
}


