import SwiftUI
import CoreData

// MARK: - Rat record for one participant

struct PentoxifyllineRatView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var participant: Participant

    @State private var ratNumber: Int?
    @State private var labID = ""
    @State private var subspecies = ""
    @State private var bodyWeight: Decimal?
    @State private var experimentDate: Date?
    @State private var loaded = false
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section("Rat") {
                LabeledContent("Original rat number") {
                    TextField("Required", value: $ratNumber, format: .number.grouping(.never))
                        .multilineTextAlignment(.trailing)
                    #if os(iOS)
                        .keyboardType(.numberPad)
                    #endif
                }
                LabeledContent("Lab ID") {
                    TextField("Optional", text: $labID)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent("Subspecies") {
                    TextField("Optional", text: $subspecies)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent("Body weight (g)") {
                    TextField("Optional", value: $bodyWeight, format: .number)
                        .multilineTextAlignment(.trailing)
                    #if os(iOS)
                        .keyboardType(.decimalPad)
                    #endif
                }
            }

            Section("Experiment date") {
                if let date = experimentDate {
                    DatePicker(
                        "Date",
                        selection: Binding(get: { date }, set: { experimentDate = $0 }),
                        displayedComponents: .date
                    )
                    Button("Remove date", role: .destructive) { experimentDate = nil }
                } else {
                    Button("Add date") { experimentDate = Date() }
                }
            }
        }
        .navigationTitle(String(format: "ID: %03d", participant.researchID))
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(!isValid)
            }
        }
        .onAppear(perform: load)
        .alert("Could not save", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var isValid: Bool {
        guard let number = ratNumber, number > 0, number <= Int(Int16.max) else { return false }
        return (bodyWeight ?? 1) > 0
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let rat = participant.relParRat else { return }
        ratNumber = rat.ratID > 0 ? Int(rat.ratID) : nil
        labID = rat.labID ?? ""
        subspecies = rat.subspecies ?? ""
        bodyWeight = rat.bodyWeight?.decimalValue
        experimentDate = rat.timestamp
    }

    private func save() {
        guard let number = ratNumber else { return }

        // The Rats record is only created here, so opening a participant leaves no blank records.
        let existing = participant.relParRat
        let rat = existing ?? Rats(context: viewContext)
        if existing == nil {
            rat.ratUUID = UUID()
            rat.relRatPar = participant
        }

        rat.ratID = Int16(number)
        rat.researchID = Int32(participant.researchID)
        rat.labID = labID.trimmingCharacters(in: .whitespacesAndNewlines)
        rat.subspecies = subspecies.trimmingCharacters(in: .whitespacesAndNewlines)
        rat.bodyWeight = bodyWeight.map { NSDecimalNumber(decimal: $0) }
        rat.timestamp = experimentDate

        do {
            try viewContext.save()
            dismiss()
        } catch {
            if existing == nil { viewContext.delete(rat) }
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - Body weight summary for the project page

struct PentoxifyllineSummarySection: View {
    @FetchRequest private var rats: FetchedResults<Rats>

    init(participants: [Participant]) {
        _rats = FetchRequest<Rats>(
            sortDescriptors: [NSSortDescriptor(key: "ratID", ascending: true)],
            predicate: NSPredicate(format: "relRatPar IN %@", participants)
        )
    }

    var body: some View {
        Section("Body weight (g)") {
            if rats.isEmpty {
                Text("No rat records yet")
                    .foregroundStyle(.secondary)
            } else {
                row("All rats", Array(rats))
                ForEach(groups, id: \.name) { group in
                    row(group.name, group.rats)
                }
            }
        }
    }

    private var groups: [(name: String, rats: [Rats])] {
        Dictionary(grouping: rats) { rat -> String in
            let value = rat.subspecies ?? ""
            return value.isEmpty ? "No subspecies" : value
        }
        .sorted { $0.key < $1.key }
        .map { (name: $0.key, rats: $0.value) }
    }

    private func row(_ name: String, _ rats: [Rats]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(name).font(.headline)
            Text(summary(rats))
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
    }

    private func summary(_ rats: [Rats]) -> String {
        let weights = rats.compactMap { $0.bodyWeight?.doubleValue }.sorted()
        let n = weights.count
        guard n > 0 else { return "No weights recorded" }

        let mean = weights.reduce(0, +) / Double(n)
        let median = n % 2 == 1 ? weights[n / 2] : (weights[n / 2 - 1] + weights[n / 2]) / 2

        var parts = ["n = \(n)", "mean \(format(mean))"]
        if n > 1 {
            // Sample standard deviation
            let squares = weights.reduce(0) { $0 + ($1 - mean) * ($1 - mean) }
            parts.append("SD \(format((squares / Double(n - 1)).squareRoot()))")
        }
        parts.append("median \(format(median))")
        parts.append("range \(format(weights[0])) to \(format(weights[n - 1]))")
        return parts.joined(separator: ", ")
    }

    private func format(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)))
    }
}

