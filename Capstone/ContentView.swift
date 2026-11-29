//  ContentView.swift
//  Capstone
//
//  Created by Matthew Low on 2026-11-26.
//

import SwiftUI

struct ContentView: View {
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
    }

    private var tabs: some View {
        Group {
            switch selection {
            case .control:
                ControlView(viewModel: control)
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
            ScreenBackground(tealVerticalOffset: selection == .control ? -54 : 46)
                .ignoresSafeArea()
        }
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
