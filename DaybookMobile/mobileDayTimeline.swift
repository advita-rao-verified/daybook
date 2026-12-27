//
//  mobileDayTimeline.swift
//  daybook.
//
//  Created by Advita Rao on 12/26/26.
//

import SwiftUI

struct MobileDayTimeline: View {

    @EnvironmentObject private var taskStore: TaskStore
    @State private var selectedTask: CalendarTask? = nil

    let selectedDate: Date

    private let hourHeight: CGFloat = 76
    private let gutterWidth: CGFloat = 52
    private let topPadding: CGFloat = 12

    private let calendar = Calendar.current

    private var dailyTasks: [CalendarTask] {
        taskStore.tasks(on: selectedDate)
    }

    // MARK: - Body

    var body: some View {
        ScrollViewReader { proxy in

            ScrollView(.vertical, showsIndicators: false) {

                ZStack(alignment: .topLeading) {

                    hourGrid

                    taskLayer

                    TimelineView(
                        .periodic(from: .now, by: 30)
                    ) { context in

                        if calendar.isDate(
                            selectedDate,
                            inSameDayAs: context.date
                        ) {
                            currentTimeLine(at: context.date)
                        }
                    }
                    .allowsHitTesting(false)
                }
                .frame(
                    height: hourHeight * 24 + topPadding * 2,
                    alignment: .topLeading
                )
            }
            .onAppear {
                proxy.scrollTo(7, anchor: .top)
            }
        }
        .sheet(item: $selectedTask) { task in
            MobileTaskDetail(task: task)
                .environmentObject(taskStore)
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Task Layer

    private var taskLayer: some View {
        GeometryReader { geometry in

            let positionedTasks = MobileTaskLayout.position(
                dailyTasks
            )

            let availableWidth = max(
                0,
                geometry.size.width - gutterWidth - 4
            )

            ForEach(positionedTasks) { item in

                let task = item.task

                let start = startPosition(for: task)
                let end = endPosition(for: task)
                let height = max(0, end - start)

                let columnWidth = availableWidth /
                    CGFloat(item.columnCount)

                let xPosition = gutterWidth + 2 +
                    CGFloat(item.column) * columnWidth

                if height > 0 {

                    Button {
                        selectedTask = task
                    } label: {

                        MobileTaskCard(
                            task: task,
                            height: height
                        )
                        .frame(
                            width: max(0, columnWidth - 3)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(task.title)
                    .offset(
                        x: xPosition,
                        y: start + topPadding
                    )
                }
            }
        }
    }

    // MARK: - Task Positioning

    private func startPosition(
        for task: CalendarTask
    ) -> CGFloat {

        let beginning = calendar.startOfDay(
            for: selectedDate
        )

        if task.start <= beginning {
            return 0
        }

        return min(
            hourHeight * 24,
            timePosition(for: task.start)
        )
    }

    private func endPosition(
        for task: CalendarTask
    ) -> CGFloat {

        let beginning = calendar.startOfDay(
            for: selectedDate
        )

        let ending = calendar.date(
            byAdding: .day,
            value: 1,
            to: beginning
        ) ?? beginning

        if task.end >= ending {
            return hourHeight * 24
        }

        return timePosition(for: task.end)
    }

    private func timePosition(
        for date: Date
    ) -> CGFloat {

        let components = calendar.dateComponents(
            [.hour, .minute, .second],
            from: date
        )

        let hours = CGFloat(components.hour ?? 0)
        let minutes = CGFloat(components.minute ?? 0)
        let seconds = CGFloat(components.second ?? 0)

        return (
            hours + minutes / 60 + seconds / 3600
        ) * hourHeight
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
        .padding(.top, topPadding)
    }

    // MARK: - Current Time Indicator

    private func currentTimeLine(
        at date: Date
    ) -> some View {

        HStack(spacing: 0) {

            Text(
                date.formatted(.dateTime.hour().minute())
            )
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
        .offset(
            y: timePosition(for: date) + topPadding - 10
        )
    }

    // MARK: - Hour Labels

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
        .environmentObject(TaskStore())
        .padding()
        .background(MobileColors.background)
        .preferredColorScheme(.dark)
}
