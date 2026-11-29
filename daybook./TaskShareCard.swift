//
//  TaskShareCard.swift
//  daybook.
//
//  Created by Advita Rao on 11/29/26.
//


import SwiftUI

struct TaskShareCard: View {
    let task: CalendarTask
    let tagName: String?

    private var accent: Color {
        task.color
    }

    private var dateText: String {
        task.start.formatted(
            .dateTime.weekday(.wide).month(.abbreviated).day()
        )
    }

    private var timeText: String {
        let start = task.start.formatted(
            date: .omitted,
            time: .shortened
        )
        let end = task.end.formatted(
            date: .omitted,
            time: .shortened
        )
        return "\(start) – \(end)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {

            HStack {
                Text("noir.")
                    .font(.system(size: 28, weight: .bold))

                Spacer()

                Text("DAYBOOK / TASK")
                    .font(.system(size: 12, weight: .medium))
                    .tracking(2)
                    .foregroundStyle(Color(hex: "#B79AA3"))
            }

            RoundedRectangle(cornerRadius: 3)
                .fill(accent)
                .frame(width: 70, height: 5)

            Text(task.title)
                .font(.system(size: 38, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 12) {
                Label(dateText, systemImage: "calendar")
                Label(timeText, systemImage: "clock")

                if let tagName, !tagName.isEmpty {
                    HStack(spacing: 10) {
                        Circle()
                            .fill(accent)
                            .frame(width: 12, height: 12)

                        Text(tagName.uppercased())
                            .font(.system(
                                size: 14,
                                weight: .semibold
                            ))
                            .tracking(1.5)
                    }
                }
            }
            .font(.system(size: 17))
            .foregroundStyle(Color(hex: "#E4CBD0"))

            if !task.subtasks.isEmpty {
                Rectangle()
                    .fill(Color(hex: "#583741"))
                    .frame(height: 1)

                VStack(alignment: .leading, spacing: 14) {
                    Text("CHECKLIST · \(task.completedCount)/\(task.subtasks.count) COMPLETE")
                        .font(.system(size: 12, weight: .semibold))
                        .tracking(1.5)
                        .foregroundStyle(Color(hex: "#B996A0"))

                    ForEach(task.subtasks) { subtask in
                        HStack(spacing: 12) {
                            Image(
                                systemName: subtask.isDone
                                    ? "checkmark.square.fill"
                                    : "square"
                            )
                            .foregroundStyle(accent)

                            Text(subtask.title)
                                .strikethrough(subtask.isDone)
                        }
                        .font(.system(size: 17))
                    }
                }
            }

            if !task.notes.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).isEmpty {
                Rectangle()
                    .fill(Color(hex: "#583741"))
                    .frame(height: 1)

                VStack(alignment: .leading, spacing: 10) {
                    Text("NOTES")
                        .font(.system(size: 12, weight: .semibold))
                        .tracking(1.5)
                        .foregroundStyle(Color(hex: "#B996A0"))

                    Text(task.notes)
                        .font(.system(size: 16))
                        .foregroundStyle(Color(hex: "#E4CBD0"))
                }
            }

            Rectangle()
                .fill(Color(hex: "#583741"))
                .frame(height: 1)

            HStack {
                Text("SHARED FROM DAYBOOK")
                    .font(.system(size: 12, weight: .medium))
                    .tracking(1.5)
                    .foregroundStyle(Color(hex: "#B996A0"))

                Spacer()

                Image(systemName: "sparkles")
                    .foregroundStyle(accent)
            }
        }
        .foregroundStyle(Color(hex: "#FFF5F6"))
        .padding(42)
        .frame(width: 680, alignment: .leading)
        .background(Color(hex: "#25151B"))
    }
}
