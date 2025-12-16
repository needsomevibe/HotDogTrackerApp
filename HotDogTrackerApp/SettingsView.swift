// SettingsView.swift
import SwiftUI
import WidgetKit

struct SettingsView: View {
    @State private var totalIcons: Int = SharedDefaults.loadTotalIcons()
    @State private var iconsToFill: Int = SharedDefaults.loadIconsToFill()
    @Environment(\.dismiss) private var dismiss

    private let allowedDurations = [24, 30, 31]

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Duration")) {
                    Picker("Days in period", selection: $totalIcons) {
                        ForEach(allowedDurations, id: \.self) { value in
                            Text("\(value) days").tag(value)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: totalIcons) { newValue in
                        SharedDefaults.saveTotalIcons(newValue)
                        // Обрезаем прогресс, если он больше нового лимита
                        let adjusted = min(iconsToFill, newValue)
                        if adjusted != iconsToFill {
                            iconsToFill = adjusted
                            SharedDefaults.saveIconsToFill(adjusted)
                        }
                        WidgetCenter.shared.reloadAllTimelines()
                    }
                }

                Section(header: Text("Progress")) {
                    HStack {
                        Text("Filled")
                        Spacer()
                        Text("\(iconsToFill)/\(totalIcons)")
                            .monospacedDigit()
                    }

                    Button(role: .destructive) {
                        iconsToFill = 0
                        SharedDefaults.saveIconsToFill(0)
                        WidgetCenter.shared.reloadAllTimelines()
                    } label: {
                        Text("Restart progress")
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}
