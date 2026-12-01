//
//  UnscheduleTaskStore.swift
//  daybook.
//
//  Created by Advita Rao on 11/29/26.
//



import Foundation
import Combine

final class UnscheduledTaskStore: ObservableObject {

    @Published var tasks: [UnscheduledTask] = [] {
        didSet {
            saveTasks()
        }
    }

    private let storageKey = "daybook.unscheduledTasks"

    init() {
        loadTasks()
    }

    // MARK: - Create

    func add(
        title: String,
        notes: String = "",
        assignedDate: Date? = nil,
        tagID: UUID? = nil,
        subtagID: UUID? = nil
    ) {
        let trimmedTitle = title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedTitle.isEmpty else { return }

        let task = UnscheduledTask(
            title: trimmedTitle,
            notes: notes,
            assignedDate: assignedDate,
            tagID: tagID,
            subtagID: subtagID
        )

        tasks.append(task)
    }

    // MARK: - Read

    func tasks(for date: Date) -> [UnscheduledTask] {
        tasks
            .filter { $0.belongsToDay(date) }
            .sorted { $0.createdAt < $1.createdAt }
    }

    var backlogTasks: [UnscheduledTask] {
        tasks
            .filter { $0.isInBacklog }
            .sorted { $0.createdAt < $1.createdAt }
    }

    // MARK: - Update

    func update(_ updatedTask: UnscheduledTask) {
        guard let index = tasks.firstIndex(
            where: { $0.id == updatedTask.id }
        ) else {
            return
        }

        tasks[index] = updatedTask
    }

    func toggleCompletion(id: UUID) {
        guard let index = tasks.firstIndex(
            where: { $0.id == id }
        ) else {
            return
        }

        tasks[index].isCompleted.toggle()

        tasks[index].completedAt = tasks[index].isCompleted
            ? Date()
            : nil
    }

    // MARK: - Move Tasks

    func moveToDay(id: UUID, date: Date) {
        guard let index = tasks.firstIndex(
            where: { $0.id == id }
        ) else {
            return
        }

        tasks[index].assignedDate = Calendar.current.startOfDay(
            for: date
        )
    }

    func moveToBacklog(id: UUID) {
        guard let index = tasks.firstIndex(
            where: { $0.id == id }
        ) else {
            return
        }

        tasks[index].assignedDate = nil
    }

    // MARK: - Delete

    func delete(id: UUID) {
        tasks.removeAll { $0.id == id }
    }

    // MARK: - Persistence

    private func saveTasks() {
        do {
            let data = try JSONEncoder().encode(tasks)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            print("Failed to save unscheduled tasks: \(error)")
        }
    }

    private func loadTasks() {
        guard let data = UserDefaults.standard.data(
            forKey: storageKey
        ) else {
            return
        }

        do {
            tasks = try JSONDecoder().decode(
                [UnscheduledTask].self,
                from: data
            )
        } catch {
            print("Failed to load unscheduled tasks: \(error)")
        }
    }
}
