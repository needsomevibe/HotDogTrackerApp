// Shared/SharedViews.swift
import SwiftUI

public struct DividerAndDateSectionView: View {
    let daysLeft: Int
    let startDate: String
    let endDate: String

    public init(daysLeft: Int, startDate: String, endDate: String) {
        self.daysLeft = daysLeft
        self.startDate = startDate
        self.endDate = endDate
    }

    public var body: some View {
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

public struct TrackerGridView: View {
    let iconsToFill: Int
    let totalIcons: Int
    let columns: [GridItem]

    let filledImageName: String = "linedIcon"
    let unfilledImageName: String = "Vector 91"

    public init(iconsToFill: Int, totalIcons: Int, columns: [GridItem]) {
        self.iconsToFill = iconsToFill
        self.totalIcons = totalIcons
        self.columns = columns
    }

    public var body: some View {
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
