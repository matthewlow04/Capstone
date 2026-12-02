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
    @State private var keyboardIsVisible = false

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
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            keyboardIsVisible = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in
            keyboardIsVisible = false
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
        ZStack {
            tabContent

            Color.clear
                .allowsHitTesting(false)
                .overlay(alignment: .bottom) { tabBar }
                .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .background {
            ScreenBackground(tealVerticalOffset: tealVerticalOffset)
                .ignoresSafeArea()
        }
    }

    private var tabContent: some View {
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
            if !keyboardIsVisible {
                // Reserve space for the independently positioned tab bar.
                tabBar.hidden().accessibilityHidden(true)
            }
        }
    }

    private var tabBar: some View {
        CapstoneTabBar(selection: $selection)
            .padding(.horizontal, DesignSystem.Spacing.space4)
            .padding(.top, 10)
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
