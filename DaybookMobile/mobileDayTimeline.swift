//
//  mobileDayTimeline.swift
//  daybook.
//
//  Created by Advita Rao on 12/26/26.
//

import SwiftUI

struct MobileDayTimeline: View {

    let selectedDate: Date

    private let hourHeight: CGFloat = 76
    private let gutterWidth: CGFloat = 52

    private let calendar = Calendar.current

    var body: some View {

        ScrollViewReader { proxy in

            ScrollView(.vertical, showsIndicators: false) {

                ZStack(alignment: .topLeading) {

                    hourGrid

                    TimelineView(.periodic(from: .now, by: 30)) { context in

                        if calendar.isDate(
                            selectedDate,
                            inSameDayAs: context.date
                        ) {
                            currentTimeLine(at: context.date)
                        }
                    }
                    .allowsHitTesting(false)
                }
                .frame(height: hourHeight * 24 + 24)
            }
            .onAppear {
                proxy.scrollTo(7, anchor: .top)
            }
        }
    }

    // MARK: - Hour Grid

    private var hourGrid: some View {

        VStack(spacing: 0) {

            ForEach(0..<24, id: \.self) { hour in

                HStack(alignment: .top, spacing: 8) {

                    Text(hourLabel(hour))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(MobileColors.muted)
                        .frame(
                            width: gutterWidth - 8,
                            alignment: .trailing
                        )
                        .offset(y: -6)

                    VStack(spacing: 0) {

                        Rectangle()
                            .fill(MobileColors.grid)
                            .frame(height: 1)

                        Spacer(minLength: 0)

                        Rectangle()
                            .fill(MobileColors.grid.opacity(0.4))
                            .frame(height: 1)

                        Spacer(minLength: 0)
                    }
                }
                .frame(height: hourHeight)
                .id(hour)
            }
        }
        .padding(.top, 12)
    }

    // MARK: - Current Time Indicator

    private func currentTimeLine(at date: Date) -> some View {

        let components = calendar.dateComponents(
            [.hour, .minute],
            from: date
        )

        let hour = CGFloat(components.hour ?? 0)
        let minute = CGFloat(components.minute ?? 0)

        let position =
            (hour + minute / 60) * hourHeight

        return HStack(spacing: 0) {

            Text(date.formatted(.dateTime.hour().minute()))
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 4)
                .padding(.vertical, 4)
                .background(
                    MobileColors.accent,
                    in: RoundedRectangle(cornerRadius: 4)
                )
                .frame(width: gutterWidth)

            Circle()
                .fill(MobileColors.accent)
                .frame(width: 7, height: 7)

            Rectangle()
                .fill(MobileColors.accent)
                .frame(height: 1.5)
        }
        .frame(height: 20)
        .offset(y: position + 2)
    }

    // MARK: - Hour Formatting

    private func hourLabel(_ hour: Int) -> String {

        let displayHour = hour % 12 == 0
            ? 12
            : hour % 12

        let period = hour < 12 ? "AM" : "PM"

        return "\(displayHour) \(period)"
    }
}

#Preview {
    MobileDayTimeline(selectedDate: Date())
        .padding()
        .background(MobileColors.background)
        .preferredColorScheme(.dark)
}

