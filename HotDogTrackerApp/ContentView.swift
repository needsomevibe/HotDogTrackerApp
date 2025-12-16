//
//  ContentView.swift
//  HotDogTrackerApp
//
//  Created by needsomevibe on 10/12/25.
//

import SwiftUI
import WidgetKit

// MARK: - Shared Defaults (App Group)
private enum SharedDefaults {
    static let suiteName = "group.com.needsomevibe.hotdogtracker"
    static let iconsKey = "iconsToFill"
    static let totalKey = "totalIcons"

    static var store: UserDefaults? {
        UserDefaults(suiteName: suiteName)
    }

    @discardableResult
    static func saveIconsToFill(_ value: Int) -> Int {
        store?.set(value, forKey: iconsKey)
        return value
    }

    static func loadIconsToFill() -> Int {
        store?.integer(forKey: iconsKey) ?? 0
    }

    @discardableResult
    static func saveTotalIcons(_ value: Int) -> Int {
        store?.set(value, forKey: totalKey)
        return value
    }

    static func loadTotalIcons() -> Int {
        if let v = store?.object(forKey: totalKey) as? Int {
            return v
        }
        return 30
    }
}

struct ContentView: View {
    @State private var iconsToFill: Int = 0
    @State private var showCompletionAlert: Bool = false

    let totalIcons: Int = SharedDefaults.loadTotalIcons()
    let columns: [GridItem] = Array(repeating: .init(.flexible(), spacing: 10), count: 6)

    private var endDateText: String {
        switch totalIcons {
        case 31: return "31"
        default: return "30"
        }
    }
    
    var body: some View {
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
                    
                    Button("Mark one more hot dog!") {
                        guard iconsToFill < totalIcons else {
                            showCompletionAlert = true
                            return
                        }
                        let newValue = iconsToFill + 1
                        iconsToFill = newValue
                        SharedDefaults.saveIconsToFill(newValue)
                        WidgetCenter.shared.reloadAllTimelines()

                        if newValue >= totalIcons {
                            showCompletionAlert = true
                        }
                    }
                    .font(.system(size: 24, weight: .bold))
                    .padding(.horizontal, 36)
                    .padding(.vertical, 26)
                    .background(Color.black)
                    .foregroundColor(.white)
                    .cornerRadius(100)
                }
            }
            .padding()
        }
        .onAppear {
            // Загружаем сохранённые значения при открытии
            let savedIcons = SharedDefaults.loadIconsToFill()
            iconsToFill = min(savedIcons, totalIcons) // защита от неконсистентности

            // Обновляем totalIcons в SharedDefaults (если понадобилось изменить)
            let sharedTotal = SharedDefaults.loadTotalIcons()
            if sharedTotal != totalIcons {
                SharedDefaults.saveTotalIcons(totalIcons)
                WidgetCenter.shared.reloadAllTimelines()
            }

            if iconsToFill >= totalIcons {
                showCompletionAlert = true
            }
        }
        .alert("All \(totalIcons) days completed!", isPresented: $showCompletionAlert) {
            Button("Restart", role: .destructive) {
                iconsToFill = 0
                SharedDefaults.saveIconsToFill(0)
                WidgetCenter.shared.reloadAllTimelines()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Do you want to restart your progress?")
        }
    }
}

// MARK: - Shared Views (local copies for the App target)
struct DividerAndDateSectionView: View {
    let daysLeft: Int
    let startDate: String
    let endDate: String

    var body: some View {
        VStack(spacing: 4) {
            Rectangle()
                .frame(width: 306, height: 1)
                .foregroundColor(.black)
                
            HStack {
                Text("\(daysLeft) days")
                    .font(.custom("Inter Tight Regular", size: 16))
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("\(startDate) — \(endDate)")
                    .font(.custom("Inter Tight Regular", size: 16))
                    .kerning(0.2)
            }
        }
    }
}

struct TrackerGridView: View {
    var iconsToFill: Int
    var totalIcons: Int
    let columns: [GridItem]

    let filledImageName: String = "linedIcon"
    let unfilledImageName: String = "Vector 91"
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(0..<totalIcons, id: \.self) { index in
                let isFilled = index < iconsToFill
                let currentImageName = isFilled ? filledImageName : unfilledImageName
                
                Image(currentImageName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 46, height: 35)
                    .foregroundColor(.black)
            }
        }
    }
}

#Preview {
    ContentView()
}
