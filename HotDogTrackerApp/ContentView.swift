//
//  ContentView.swift
//  HotDogTrackerApp
//
//  Created by needsomevibe on 10/12/25.
//

import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var iconsToFill: Int = 0
    @State private var showCompletionAlert: Bool = false
    @State private var showSettings: Bool = false
    @State private var showRestartConfirm: Bool = false

    @State private var totalIcons: Int = SharedDefaults.loadTotalIcons()
    let columns: [GridItem] = Array(repeating: .init(.flexible(), spacing: 10), count: 6)

    private var endDateText: String {
        switch totalIcons {
        case 24: return "24"
        case 31: return "31"
        default: return "30"
        }
    }

    private var isCompleted: Bool {
        iconsToFill >= totalIcons
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack(alignment: .center, spacing: 15) {
                    Image("Frame")

                    Spacer()

                    DividerAndDateSectionView(
                        daysLeft: max(0, totalIcons - iconsToFill),
                        startDate: "01",
                        endDate: endDateText
                    )

                    VStack {
                        TrackerGridView(iconsToFill: iconsToFill, totalIcons: totalIcons, columns: columns)

                        Spacer()

                        Button(isCompleted ? "Completed" : "Mark one more hot dog!") {
                            addOne()
                        }
                        .font(.system(size: 24, weight: .bold))
                        .padding(.horizontal, 36)
                        .padding(.vertical, 26)
                        .background(isCompleted ? Color.gray : Color.black)
                        .foregroundColor(.white)
                        .cornerRadius(100)
                        .disabled(isCompleted)
                        .padding(.top, 8)
                    }
                }
                .padding()
            }
            .onAppear {
                // Загружаем сохранённые значения при открытии
                totalIcons = SharedDefaults.loadTotalIcons()
                let savedIcons = SharedDefaults.loadIconsToFill()
                iconsToFill = min(max(0, savedIcons), totalIcons) // нормализация

                if isCompleted {
                    showCompletionAlert = true
                }
            }
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        showRestartConfirm = true
                    } label: {
                        Image(systemName: "repeat")
                    }
                    .accessibilityLabel("Restart progress")
                    .help("Restart progress")

                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                    .help("Open Settings")
                }
            }
            .sheet(isPresented: $showSettings, onDismiss: syncFromSharedDefaults) {
                SettingsView()
            }
            .alert("All \(totalIcons) days completed!", isPresented: $showCompletionAlert) {
                Button("Restart", role: .destructive) { restart() }
                Button("OK", role: .cancel) { }
            } message: {
                Text("Do you want to restart your progress?")
            }
            .alert("Restart progress?", isPresented: $showRestartConfirm) {
                Button("Restart", role: .destructive) { restart() }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This will reset your filled hot dogs to 0.")
            }
        }
    }

    private func addOne() {
        guard iconsToFill < totalIcons else {
            showCompletionAlert = true
            return
        }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
            iconsToFill += 1
        }
        SharedDefaults.saveIconsToFill(iconsToFill)
        WidgetCenter.shared.reloadAllTimelines()
        if iconsToFill >= totalIcons {
            showCompletionAlert = true
        }
    }

    private func restart() {
        withAnimation(.easeInOut(duration: 0.2)) {
            iconsToFill = 0
        }
        SharedDefaults.saveIconsToFill(0)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func syncFromSharedDefaults() {
        // Синхронизируемся после закрытия настроек: totalIcons мог измениться
        let newTotal = SharedDefaults.loadTotalIcons()
        totalIcons = newTotal
        let saved = SharedDefaults.loadIconsToFill()
        iconsToFill = min(max(0, saved), newTotal)
    }
}

#Preview {
    ContentView()
}
