//
//  UnscheduledTask.swift
//  daybook.
//
//  Created by Advita Rao on 11/30/26.
//


import Foundation

struct UnscheduledTask: Identifiable, Codable, Equatable {

    var id: UUID
    var title: String
    var notes: String

    // nil means the task is in the backlog
    var assignedDate: Date?

    var tagID: UUID?
    var subtagID: UUID?

    var isCompleted: Bool
    var completedAt: Date?
    var createdAt: Date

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
