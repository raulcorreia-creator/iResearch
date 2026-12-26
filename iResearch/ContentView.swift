//
//  ContentView.swift
//  iResearch
//
//  Created by Raul Correia on 11/06/2026.
//

import SwiftUI

struct ContentView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var selectedTab: AppTab? = .projects

    var body: some View {
        if horizontalSizeClass == .regular {
            NavigationSplitView {
                List(selection: $selectedTab) {
                    ForEach(AppTab.allCases) { tab in
                        Label(tab.title, systemImage: tab.icon)
                            .tag(tab)
                    }
                }
                .navigationTitle("iResearch")
            } detail: {
                if let selectedTab {
                    selectedTab.destination
                } else {
                    Text("Select a section")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationSplitViewStyle(.balanced)
        } else {
            TabView(selection: Binding(
                get: { selectedTab ?? .projects },
                set: { selectedTab = $0 }
            )) {
                ForEach(AppTab.allCases) { tab in
                    tab.destination
                        .tabItem {
                            Label(tab.title, systemImage: tab.icon)
                        }
                        .tag(tab)
                }
            }
        }
    }
}

enum AppTab: String, CaseIterable, Identifiable {
    case projects
    case participants
    case humanSubjects
    case rats
    case statistics

    var id: String { rawValue }

    var title: String {
        switch self {
        case .projects:      return "Projects"
        case .participants:  return "All Participants"
        case .humanSubjects: return "Humans"
        case .rats:          return "Rats"          // new
        case .statistics:    return "Statistics"
        }
    }

    var icon: String {
        switch self {
        case .projects:      return "folder.fill"
        case .participants:  return "person.2.fill"
        case .humanSubjects: return "person.fill.checkmark"
        case .rats:          return "pawprint.fill" // new
        case .statistics:    return "chart.bar.fill"
        }
    }

    @ViewBuilder
    var destination: some View {
        switch self {
        case .projects:
            NavigationStack { ProjectsView() }
        case .participants:
            NavigationStack { AllParticipantsView() }
        case .humanSubjects:
            NavigationStack { AllHumanSubjectsView() }
        case .rats:
            NavigationStack { AllRatsView() }
        case .statistics:
            NavigationStack { StatisticsView() }
        }
    }
}
