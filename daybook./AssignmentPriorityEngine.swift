//
//  AssignmentPriorityEngine.swift
//  daybook.
//
//  Created by Advita Rao on 12/28/26.
//

import Foundation

// MARK: - Priority Levels

enum AssignmentPriorityLevel: String, Codable, CaseIterable {

    case critical = "Critical"
    case high = "High"
    case medium = "Medium"
    case low = "Low"
    case completed = "Completed"

    var colorHex: String {
        switch self {
        case .critical: return "#F16B78"
        case .high: return "#E5A36D"
        case .medium: return "#D9C17A"
        case .low: return "#91B895"
        case .completed: return "#777780"
        }
    }
}

// MARK: - Priority Result

struct AssignmentPriorityResult {

    let score: Int
    let level: AssignmentPriorityLevel

    let workloadPressure: Double
    let deadlineUrgency: Double
    let importance: Double
    let assignmentAge: Double

    let availableMinutes: Int
    let remainingMinutes: Int

    var hasInsufficientTime: Bool {
        remainingMinutes > availableMinutes
    }

    var shortageMinutes: Int {
        max(0, remainingMinutes - availableMinutes)
    }
}

// MARK: - Priority Engine

enum AssignmentPriorityEngine {

    static func calculate(
        for assignment: DaybookAssignment,
        availableMinutes: Int,
        now: Date = Date()
    ) -> AssignmentPriorityResult {

        let available = max(0, availableMinutes)
        let remaining = assignment.remainingMinutes

        // Completed assignments

        if assignment.isCompleted {
            return AssignmentPriorityResult(
                score: 0,
                level: .completed,
                workloadPressure: 0,
                deadlineUrgency: 0,
                importance: 0,
                assignmentAge: 0,
                availableMinutes: available,
                remainingMinutes: 0
            )
        }

        // MARK: - Workload Pressure

        let workloadPressure: Double

        if available == 0 {
            workloadPressure = remaining > 0 ? 1 : 0
        } else {
            workloadPressure = min(
                1,
                Double(remaining) / Double(available)
            )
        }

        // MARK: - Deadline Urgency

        let hoursUntilDue = max(
            0,
            assignment.dueDate.timeIntervalSince(now) / 3600
        )

        let deadlineUrgency = 24 / (24 + hoursUntilDue)

        // MARK: - Importance

        let importance: Double

        switch assignment.importance {
        case .low:
            importance = 0.2

        case .normal:
            importance = 0.6

        case .high:
            importance = 1.0
        }

        // MARK: - Assignment Age

        let ageInDays = max(
            0,
            now.timeIntervalSince(assignment.createdAt) / 86400
        )

        let assignmentAge = min(1, ageInDays / 14)

        // MARK: - Weighted Score

        var score = Int(
            (
                workloadPressure * 45 +
                deadlineUrgency * 35 +
                importance * 15 +
                assignmentAge * 5
            ).rounded()
        )

        // Overdue assignments

        if assignment.dueDate <= now {
            score = 100
        }

        // Insufficient available time

        else if remaining > available {
            score = max(score, 90)
        }

        // Due within 24 hours

        else if hoursUntilDue <= 24 {
            score = max(score, 55)
        }

        score = min(100, max(0, score))

        // MARK: - Priority Classification

        let level: AssignmentPriorityLevel

        switch score {
        case 80...100:
            level = .critical

        case 55..<80:
            level = .high

        case 30..<55:
            level = .medium

        default:
            level = .low
        }

        return AssignmentPriorityResult(
            score: score,
            level: level,
            workloadPressure: workloadPressure,
            deadlineUrgency: deadlineUrgency,
            importance: importance,
            assignmentAge: assignmentAge,
            availableMinutes: available,
            remainingMinutes: remaining
        )
    }
}
