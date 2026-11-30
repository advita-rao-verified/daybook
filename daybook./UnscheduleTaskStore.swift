//
//  UnscheduleTaskStore.swift
//  daybook.
//
//  Created by Advita Rao on 11/29/26.
//


import Foundation

struct UnscheduledTask: Identifiable, Codable, Equatable {

    // MARK: - Identity

    var id: UUID

    // MARK: - Task Information

    var title: String
    var notes: String

    // MARK: - Organization

    // nil = general backlog
    // date = daily unscheduled task
    var assignedDate: Date?

    // Connects to Daybook's existing tag system
    var tagID: UUID?
    var subtagID: UUID?

    // MARK: - Completion

    var isCompleted: Bool
    var completedAt: Date?

    // MARK: - Metadata

    var createdAt: Date

    // MARK: - Initializer

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        assignedDate: Date? = nil,
        tagID: UUID? = nil,
        subtagID: UUID? = nil,
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.assignedDate = assignedDate
        self.tagID = tagID
        self.subtagID = subtagID
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.createdAt = createdAt
    }

    // MARK: - Helpers

    var isInBacklog: Bool {
        assignedDate == nil
    }

    func belongsToDay(_ date: Date) -> Bool {
        guard let assignedDate else {
            return false
        }

        return Calendar.current.isDate(
            assignedDate,
            inSameDayAs: date
        )
    }
}
