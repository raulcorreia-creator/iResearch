//
//  ProjectsView.swift
//  iResearch
//
//  Created by Raul Correia on 11/06/2026.
//

import SwiftUI
import CoreData

struct ProjectsView: View {
    @Environment(\.managedObjectContext) private var viewContext

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Project.projectName, ascending: true)],
        animation: .default
    ) private var projects: FetchedResults<Project>

    @State private var showingAddSheet = false

    var body: some View {
        CenterOutLayout {
            ForEach(projects) { project in
                NavigationLink(destination: ProjectDetailView(project: project)) {
                    ProjectBlockView(project: project)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .navigationTitle("Projects")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingAddSheet = true
                } label: {
                    Image(systemName: "folder.badge.plus")
                }
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            AddProjectView()
        }
        .overlay {
            if projects.isEmpty {
                ContentUnavailableView(
                    "No Projects",
                    systemImage: "folder",
                    description: Text("Tap + to add your first project")
                )
            }
        }
    }
    
    // MARK: - Project Block
    struct ProjectBlockView: View {
        @ObservedObject var project: Project

        var blockColor: Color {
            Color(hex: project.colorHex ?? "8E8E93")
        }

        var body: some View {
            VStack {
                Spacer()
                Text(project.projectName ?? "Unnamed")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
                Spacer()
            }
            .padding(8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(blockColor, in: RoundedRectangle(cornerRadius: 16))
        }
    }

}
