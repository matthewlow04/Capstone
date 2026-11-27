//  ContentView.swift
//  Capstone
//
//  Created by Matthew Low on 2026-11-26.
//

import SwiftUI

struct ContentView: View {
    @State private var selection: CapstoneTab = .control

    var body: some View {
        Group {
            switch selection {
            case .control:
                ControlView()
            case .missions:
                MissionView()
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
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
