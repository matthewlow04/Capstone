//  ContentView.swift
//  Capstone
//
//  Created by Matthew Low on 2026-11-26.
//

import SwiftUI

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var control = ControlViewModel()
    @State private var selection: CapstoneTab = .control
    @State private var selectedMission: MissionViewModel.Mission?

    var body: some View {
        ZStack {
            tabs
                .allowsHitTesting(selectedMission == nil)
                .accessibilityHidden(selectedMission != nil)

            if let selectedMission {
                MissionDetailView(mission: selectedMission) { showMission(nil) }
                    .transition(.move(edge: .trailing))
                    .zIndex(1)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                control.disconnectSteering()
            } else if phase == .inactive {
                control.stopSteering()
            }
        }
    }

    private var tabs: some View {
        Group {
            switch selection {
            case .control:
                if control.activeMission == nil {
                    StartMissionView(viewModel: control)
                } else {
                    ControlView(viewModel: control)
                }
            case .missions:
                MissionView(onSelectMission: showMission)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CapstoneTabBar(selection: $selection)
                .padding(.horizontal, DesignSystem.Spacing.space4)
                .padding(.top, 10)
        }
        .background {
            ScreenBackground(tealVerticalOffset: tealVerticalOffset)
                .ignoresSafeArea()
        }
    }

    private var tealVerticalOffset: CGFloat {
        guard selection == .control else { return 46 }
        return control.activeMission == nil ? -14 : -54
    }

    private func showMission(_ mission: MissionViewModel.Mission?) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.3)) {
            selectedMission = mission
        }
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
