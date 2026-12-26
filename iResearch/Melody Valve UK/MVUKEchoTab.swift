//
//  MVUKEchoTab.swift
//  iResearch
//
//  Created by Raul Correia on 11/07/2026.
//

import SwiftUI
import CoreData

// MARK: - Echo Tab
struct MVUKEchoTab: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var record: MelodyValveUK

    @State private var showingAddEcho = false

    var echos: [Echo] {
        let set = record.echos as? Set<Echo> ?? []
        return set.sorted { ($0.date ?? .distantPast) < ($1.date ?? .distantPast) }
    }

    // MARK: - Status Color
    private func statusColor(for echo: Echo) -> Color {
        guard let echoDate = echo.date, let surgeryDate = record.dateOfSurgery else {
            return .gray
        }
        if Calendar.current.isDate(echoDate, inSameDayAs: surgeryDate) {
            return .blue
        } else if echoDate < surgeryDate {
            return .red
        } else {
            return .green
        }
    }

    var body: some View {
        Form {
            Section {
                if echos.isEmpty {
                    Text("No echo studies recorded")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(echos) { echo in
                        NavigationLink(destination: EditEchoView(echo: echo)) {
                            HStack(alignment: .top, spacing: 10) {
                                Circle()
                                    .fill(statusColor(for: echo))
                                    .frame(width: 10, height: 10)
                                    .padding(.top, 5)

                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(echo.type ?? "Unknown")
                                            .font(.headline)
                                        Spacer()
                                        if let date = echo.date {
                                            Text(date, style: .date)
                                                .font(.subheadline)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    HStack(spacing: 12) {
                                        if echo.mvMeanGradient > 0 {
                                            Text(String(format: "Mean %.1f mmHg", echo.mvMeanGradient))
                                        }
                                        if echo.mvPeakGradient > 0 {
                                            Text(String(format: "Peak %.1f mmHg", echo.mvPeakGradient))
                                        }
                                    }
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    if let mr = echo.mrGrade, !mr.isEmpty {
                                        Text("MR: \(mr)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .onDelete(perform: deleteEcho)
                }
            } header: {
                HStack {
                    Text("Echo Studies (\(echos.count))")
                    Spacer()
                    Button {
                        showingAddEcho = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(.tint)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddEcho) {
            AddEchoView(record: record)
        }
    }

    private func deleteEcho(at offsets: IndexSet) {
        offsets.map { echos[$0] }.forEach { viewContext.delete($0) }
        try? viewContext.save()
    }
}


// MARK: - Edit Echo View
struct EditEchoView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var echo: Echo

    @State private var date: Date = Date()
    @State private var type: String = "TTE"
    @State private var mvMeanGradient: String = ""
    @State private var mvPeakGradient: String = ""
    @State private var mvAnnulusSize: String = ""
    @State private var mrGrade: String = ""
    @State private var trGrade: String = ""
    @State private var trVelocity: String = ""
    @State private var ef: String = ""
    @State private var efDescriptive: String = ""
    @State private var rvFunction: String = ""
    @State private var lvotVelocity: String = ""
    @State private var notes: String = ""

    let echoTypes = ["TTE", "TOE"]
    let gradeOptions = ["None", "Trivial", "Mild", "Moderate", "Severe"]
    let efDescriptiveOptions = ["Normal", "Mildly reduced", "Moderately reduced", "Severely reduced"]
    let rvFunctionOptions = ["Normal", "Mildly reduced", "Moderately reduced", "Severely reduced"]

    var body: some View {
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
        .navigationTitle("Edit Echo")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") { saveChanges() }
            }
        }
        .onAppear {
            loadValues()
        }
        .onDisappear{
            saveChanges()
        }
    }

    private func loadValues() {
        date = echo.date ?? Date()
        type = echo.type ?? "TTE"
        mvMeanGradient = echo.mvMeanGradient > 0 ? String(echo.mvMeanGradient) : ""
        mvPeakGradient = echo.mvPeakGradient > 0 ? String(echo.mvPeakGradient) : ""
        mvAnnulusSize = echo.mvAnnulusSize > 0 ? String(echo.mvAnnulusSize) : ""
        mrGrade = echo.mrGrade ?? ""
        trGrade = echo.trGrade ?? ""
        trVelocity = echo.trVelocity > 0 ? String(echo.trVelocity) : ""
        ef = echo.ef > 0 ? String(echo.ef) : ""
        efDescriptive = echo.efDescriptive ?? ""
        rvFunction = echo.rvFunction ?? ""
        lvotVelocity = echo.lvotVelocity > 0 ? String(echo.lvotVelocity) : ""
        notes = echo.notes ?? ""
    }

    private func saveChanges() {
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
        try? viewContext.save()
        dismiss()
    }
}
