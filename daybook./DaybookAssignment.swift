//
//  DaybookAssignment.swift
//  daybook.
//
//  Created by Advita Rao on 12/28/26.
//

import Foundation

enum AssignmentImportance: String, Codable, CaseIterable {
    case low = "Low"
    case normal = "Normal"
    case high = "High"
}

struct DaybookAssignment: Identifiable, Codable, Equatable {

    var id: UUID = UUID()

    var title: String
    var notes: String = ""

    // MARK: - Deadline

    var dueDate: Date
    var createdAt: Date = Date()

    // MARK: - Workload

    var estimatedMinutes: Int
    var completedMinutes: Int = 0

    // MARK: - Importance

    var importance: AssignmentImportance = .normal

    // MARK: - Tags

    var tagID: UUID? = nil
    var subtagID: UUID? = nil

    // MARK: - Completion

    var isCompleted: Bool = false

    // MARK: - Calculated Properties

    var remainingMinutes: Int {
        max(0, estimatedMinutes - completedMinutes)
    }

    var remainingHours: Double {
        Double(remainingMinutes) / 60
    }

    var progress: Double {
        if isCompleted {
            return 1
        }

        guard estimatedMinutes > 0 else {
            return 0
        }

        return min(
            1,
            max(
                0,
                Double(completedMinutes) /
                Double(estimatedMinutes)
            )
        )
    }

    var daysRemaining: Int {
        let calendar = Calendar.current

        return calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: Date()),
            to: calendar.startOfDay(for: dueDate)
        ).day ?? 0
    }

    var isOverdue: Bool {
        !isCompleted && dueDate < Date()
    }

    var isDueToday: Bool {
        Calendar.current.isDateInToday(dueDate)
    }

    var isDueTomorrow: Bool {
        Calendar.current.isDateInTomorrow(dueDate)
    }
}

