//
//  mobileCalendarView.swift
//  daybook.
//
//  Created by Advita Rao on 12/26/26.
//

import SwiftUI

enum MobileCalendarMode: String, CaseIterable {
    case day = "Day"
    case week = "Week"
    case month = "Month"
}

struct MobileCalendarView: View {

    @State private var selectedDate = Date()
    @State private var mode: MobileCalendarMode = .day

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = 2
        return calendar
    }

    private var weekDates: [Date] {
        guard let start = calendar.dateInterval(
            of: .weekOfYear,
            for: selectedDate
        )?.start else {
            return []
        }

        return (0..<7).compactMap {
            calendar.date(
                byAdding: .day,
                value: $0,
                to: start
            )
        }
    }

    var body: some View {
        VStack(spacing: 16) {

            calendarHeader

            weekStrip

            modePicker

            Divider()
                .overlay(MobileColors.grid)

            switch mode {

            case .day:
                MobileDayTimeline(selectedDate: selectedDate)

            case .week:
                Spacer()

            case .month:
                Spacer()
            }        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .background(MobileColors.background)
        .foregroundStyle(MobileColors.pale)
    }

    // MARK: - Calendar Header

    private var calendarHeader: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack {

                Text(
                    selectedDate.formatted(
                        .dateTime.month(.wide).year()
                    )
                )
                .font(.system(size: 26, weight: .bold))

                Spacer()

                Button {
                    navigate(-1)
                } label: {
                    Image(systemName: "chevron.left")
                        .frame(width: 32, height: 32)
                }

                Button {
                    navigate(1)
                } label: {
                    Image(systemName: "chevron.right")
                        .frame(width: 32, height: 32)
                }
            }

            HStack {

                Text(
                    selectedDate.formatted(
                        .dateTime.weekday(.wide)
                            .month(.wide).day()
                    )
                )
                .font(.system(size: 13))
                .foregroundStyle(MobileColors.muted)

                Spacer()

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedDate = Date()
                    }
                } label: {
                    Text("Today")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(MobileColors.accent)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            MobileColors.field,
                            in: RoundedRectangle(cornerRadius: 8)
                        )
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Week Strip

    private var weekStrip: some View {
        HStack(spacing: 6) {

            ForEach(weekDates, id: \.self) { date in

                let isSelected = calendar.isDate(
                    date,
                    inSameDayAs: selectedDate
                )

                let isToday = calendar.isDateInToday(date)

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedDate = date
                    }
                } label: {

                    VStack(spacing: 9) {

                        Text(
                            date.formatted(
                                .dateTime.weekday(.narrow)
                            )
                        )
                        .font(.system(size: 11))
                        .foregroundStyle(
                            isSelected
                            ? Color.white
                            : MobileColors.muted
                        )

                        Text(
                            "\(calendar.component(.day, from: date))"
                        )
                        .font(.system(size: 17, weight: .semibold))

                        Circle()
                            .fill(
                                isToday
                                ? (isSelected
                                   ? Color.white
                                   : MobileColors.accent)
                                : Color.clear
                            )
                            .frame(width: 4, height: 4)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(
                        isSelected
                        ? Color.white
                        : MobileColors.pale
                    )
                    .background(
                        isSelected
                        ? MobileColors.accent
                        : MobileColors.surface,
                        in: RoundedRectangle(cornerRadius: 12)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Calendar Mode

    private var modePicker: some View {
        HStack(spacing: 4) {

            ForEach(MobileCalendarMode.allCases, id: \.self) { item in

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        mode = item
                    }
                } label: {

                    Text(item.rawValue)
                        .font(.system(size: 13, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .foregroundStyle(
                            mode == item
                            ? MobileColors.pale
                            : MobileColors.muted
                        )
                        .background(
                            mode == item
                            ? MobileColors.field
                            : Color.clear,
                            in: RoundedRectangle(cornerRadius: 7)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            MobileColors.surface,
            in: RoundedRectangle(cornerRadius: 10)
        )
    }

    // MARK: - Date Navigation

    private func navigate(_ direction: Int) {

        let component: Calendar.Component

        switch mode {
        case .day:
            component = .day
        case .week:
            component = .weekOfYear
        case .month:
            component = .month
        }

        withAnimation(.easeInOut(duration: 0.2)) {
            selectedDate = calendar.date(
                byAdding: component,
                value: direction,
                to: selectedDate
            ) ?? selectedDate
        }
    }
}

#Preview {
    MobileCalendarView()
        .preferredColorScheme(.dark)
}
