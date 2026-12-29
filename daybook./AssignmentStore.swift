//
//  AssignmentStore.swift
//  daybook.
//
//  Created by Advita Rao on 12/28/26.
//

import Foundation
import Combine

@MainActor
final class AssignmentStore: ObservableObject {

    @Published private(set) var assignments: [DaybookAssignment] = [] {
        didSet {
            saveAssignments()
        }
    }

    private let storageKey = "daybook.savedAssignments"

    init() {
        loadAssignments()
    }

    // MARK: - Save

    private func saveAssignments() {
        guard let data = try? JSONEncoder().encode(assignments) else {
            return
        }

        UserDefaults.standard.set(
            data,
            forKey: storageKey
        )
    }

    // MARK: - Load

    private func loadAssignments() {
        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ),
        let saved = try? JSONDecoder().decode(
            [DaybookAssignment].self,
            from: data
        ) else {
            return
        }

        assignments = saved
    }

    // MARK: - Create or Update

    func save(_ assignment: DaybookAssignment) {

        var updated = assignment

        updated.title = updated.title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !updated.title.isEmpty else {
            return
        }

        updated.estimatedMinutes = max(
            1,
            updated.estimatedMinutes
        )

        updated.completedMinutes = max(
            0,
            updated.completedMinutes
        )

        if let index = assignments.firstIndex(
            where: { $0.id == updated.id }
        ) {
            assignments[index] = updated
        } else {
            assignments.append(updated)
        }
    }

    // MARK: - Delete

    func delete(id: UUID) {
        assignments.removeAll {
            $0.id == id
        }
    }

    // MARK: - Track Progress

    func logWork(id: UUID, minutes: Int) {

        guard minutes > 0,
              let index = assignments.firstIndex(
                where: { $0.id == id }
              ),
              !assignments[index].isCompleted
        else {
            return
        }

        assignments[index].completedMinutes += minutes
    }

    // MARK: - Complete Assignment

    func markCompleted(id: UUID) {

        guard let index = assignments.firstIndex(
            where: { $0.id == id }
        ) else {
            return
        }

        assignments[index].isCompleted = true
    }

    // MARK: - Reopen Assignment

    func reopen(id: UUID) {

        guard let index = assignments.firstIndex(
            where: { $0.id == id }
        ) else {
            return
        }

        assignments[index].isCompleted = false
    }

    // MARK: - Filtered Assignments

    var activeAssignments: [DaybookAssignment] {
        assignments.filter {
            !$0.isCompleted
        }
    }

    var completedAssignments: [DaybookAssignment] {
        assignments.filter {
            $0.isCompleted
        }
    }

    var overdueAssignments: [DaybookAssignment] {
        activeAssignments.filter {
            $0.isOverdue
        }
    }

    var dueToday: [DaybookAssignment] {
        activeAssignments.filter {
            $0.isDueToday
        }
    }

    var dueTomorrow: [DaybookAssignment] {
        activeAssignments.filter {
            $0.isDueTomorrow
        }
    }

    // MARK: - Workload Statistics

    var totalRemainingMinutes: Int {
        activeAssignments.reduce(0) {
            $0 + $1.remainingMinutes
        }
    }

    var totalRemainingHours: Double {
        Double(totalRemainingMinutes) / 60
    }

    // MARK: - Priority Sorting

    func prioritizedAssignments(
        availableMinutes: (DaybookAssignment) -> Int,
        now: Date = Date()
    ) -> [DaybookAssignment] {

        let ranked = activeAssignments.map { assignment in

            let result = AssignmentPriorityEngine.calculate(
                for: assignment,
                availableMinutes: availableMinutes(assignment),
                now: now
            )

            return (
                assignment: assignment,
                score: result.score
            )
        }

        return ranked.sorted { first, second in

            if first.score == second.score {
                return first.assignment.dueDate
                    < second.assignment.dueDate
            }

            return first.score > second.score

        }.map {
            $0.assignment
        }
    }
}

