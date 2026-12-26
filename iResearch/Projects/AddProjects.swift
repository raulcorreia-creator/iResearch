//
//  AddProjectView.swift
//  iResearch
//
//  Created by Raul Correia on 11/06/2026.
//

import SwiftUI
import CoreData

struct AddProjectView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss

    @State private var projectName = ""
    @State private var projectID = ""
    @State private var selectedColor: Color = .blue

    var isSaveDisabled: Bool {
        projectName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Project Details") {
                    TextField("Project Name", text: $projectName)
                    TextField("Project ID (optional)", text: $projectID)
                    ColorPicker("Project Color", selection: $selectedColor, supportsOpacity: false)
                }
            }
            .navigationTitle("New Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(isSaveDisabled)
                }
            }
        }
    }

    private func save() {
        let project = Project(context: viewContext)
        project.projectName = projectName.trimmingCharacters(in: .whitespaces)
        project.projectID = projectID.trimmingCharacters(in: .whitespaces)
        project.projectUUID = UUID()
        project.colorHex = selectedColor.toHex()

        try? viewContext.save()
        dismiss()
    }
}

#Preview {
    AddProjectView()
        .environment(\.managedObjectContext,
            PersistenceController.preview.container.viewContext)
}
