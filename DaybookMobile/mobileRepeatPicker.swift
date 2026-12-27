//
//  mobileRepeatPicker.swift
//  daybook.
//
//  Created by Advita Rao on 12/27/26.
//

import SwiftUI

struct MobileRepeatPicker: View {

    @Binding var repeatsWeekly: Bool
    @Binding var repeatDays: Set<Int>

    let selectedDate: Date

    private let weekdays: [(id: Int, label: String)] = [
        (2, "M"),
        (3, "T"),
        (4, "W"),
        (5, "T"),
        (6, "F"),
        (7, "S"),
        (1, "S")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {

            Toggle(isOn: $repeatsWeekly) {

                HStack(spacing: 12) {

                    Image(systemName: "repeat")
                        .font(.system(size: 19))
                        .foregroundStyle(MobileColors.accent)

                    VStack(alignment: .leading, spacing: 4) {

                        Text("Repeat weekly")
                            .font(.system(size: 14, weight: .medium))

                        Text("Automatically repeat this task")
                            .font(.system(size: 11))
                            .foregroundStyle(MobileColors.muted)
                    }
                }
            }
            .tint(MobileColors.accent)
            .onChange(of: repeatsWeekly) { _, enabled in

                if enabled && repeatDays.isEmpty {

                    let weekday = Calendar.current.component(
                        .weekday,
                        from: selectedDate
                    )

                    repeatDays.insert(weekday)
                }
            }

            if repeatsWeekly {

                Divider()

                HStack(spacing: 5) {

                    ForEach(weekdays, id: \.id) { day in

                        dayButton(
                            id: day.id,
                            label: day.label
                        )
                    }
                }

                HStack(spacing: 6) {

                    presetButton(
                        "Every day",
                        days: [1, 2, 3, 4, 5, 6, 7]
                    )

                    presetButton(
                        "Weekdays",
                        days: [2, 3, 4, 5, 6]
                    )

                    presetButton(
                        "Weekends",
                        days: [1, 7]
                    )
                }

                Text(repeatDescription)
                    .font(.system(size: 11))
                    .foregroundStyle(MobileColors.muted)
            }
        }
        .padding(16)
        .background(
            MobileColors.surface,
            in: RoundedRectangle(cornerRadius: 14)
        )
        .animation(.easeInOut(duration: 0.2), value: repeatsWeekly)
    }

    // MARK: - Day Button

    private func dayButton(
        id: Int,
        label: String
    ) -> some View {

        let isSelected = repeatDays.contains(id)

        return Button {

            if isSelected {
                repeatDays.remove(id)
            } else {
                repeatDays.insert(id)
            }

        } label: {

            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(
                    isSelected
                    ? Color.white
                    : MobileColors.muted
                )
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(
                    isSelected
                    ? MobileColors.accent
                    : MobileColors.field,
                    in: Circle()
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            Calendar.current.weekdaySymbols[id - 1]
        )
        .accessibilityAddTraits(
            isSelected ? .isSelected : []
        )
    }

    // MARK: - Presets

    private func presetButton(
        _ title: String,
        days: Set<Int>
    ) -> some View {

        let isSelected = repeatDays == days

        return Button {

            repeatDays = days

        } label: {

            Text(title)
                .font(.system(size: 11, weight: .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .foregroundStyle(
                    isSelected
                    ? Color.white
                    : MobileColors.pale
                )
                .background(
                    isSelected
                    ? MobileColors.accent.opacity(0.5)
                    : MobileColors.field,
                    in: RoundedRectangle(cornerRadius: 8)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Description

    private var repeatDescription: String {

        if repeatDays.isEmpty {
            return "Select at least one day"
        }

        if repeatDays.count == 7 {
            return "Repeats every day"
        }

        if repeatDays == Set([2, 3, 4, 5, 6]) {
            return "Repeats every weekday"
        }

        if repeatDays == Set([1, 7]) {
            return "Repeats every weekend"
        }

        let names = weekdays
            .filter { repeatDays.contains($0.id) }
            .map {
                Calendar.current.shortWeekdaySymbols[$0.id - 1]
            }

        return "Repeats on " + names.joined(separator: ", ")
    }
}
