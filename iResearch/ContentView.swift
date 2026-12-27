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
    @State private var columnVisibility: NavigationSplitViewVisibility = .all

    var body: some View {
        if horizontalSizeClass == .regular {
            NavigationSplitView(columnVisibility: $columnVisibility) {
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
            .environment(\.sidebarVisibility, $columnVisibility)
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

// MARK: - Sidebar control

extension EnvironmentValues {
    @Entry var sidebarVisibility: Binding<NavigationSplitViewVisibility> = .constant(.automatic)
}

private struct SidebarModifier: ViewModifier {
    @Environment(\.sidebarVisibility) private var sidebarVisibility
    let visibility: NavigationSplitViewVisibility

    func body(content: Content) -> some View {
        content.onAppear {
            withAnimation { sidebarVisibility.wrappedValue = visibility }
        }
    }
}

extension View {
    /// Shows or hides the side panel when this view appears.
    func sidebar(_ visibility: NavigationSplitViewVisibility) -> some View {
        modifier(SidebarModifier(visibility: visibility))
    }
}

// MARK: - Tabs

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
        case .rats:          return "Rats"
        case .statistics:    return "Statistics"
        }
    }

    var icon: String {
        switch self {
        case .projects:      return "folder.fill"
        case .participants:  return "person.2.fill"
        case .humanSubjects: return "person.fill.checkmark"
        case .rats:          return "pawprint.fill"
        case .statistics:    return "chart.bar.fill"
        }
    }

    @ViewBuilder
    var destination: some View {
        switch self {
        case .projects:
            NavigationStack { ProjectsView().sidebar(.all) }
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
