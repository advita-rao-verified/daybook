//
//  UnscheduledTaskView.swift
//  daybook.
//
//  Created by Advita Rao on 11/30/26.
//


import SwiftUI

struct UnscheduledTasksView: View {

    @ObservedObject var store: UnscheduledTaskStore
    @ObservedObject var tagStore: TagStore

    let selectedDate: Date

    @State private var selectedTab = 0
    @State private var newTaskTitle = ""

    private var displayedTasks: [UnscheduledTask] {
        selectedTab == 0
            ? store.tasks(for: selectedDate)
            : store.backlogTasks
    }

    private var remainingCount: Int {
        displayedTasks.filter { !$0.isCompleted }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {

            // MARK: - Tabs

            HStack(spacing: 8) {
                tabButton("day", index: 0)
                tabButton("backlog", index: 1)
            }

            // MARK: - Progress

            HStack {
                Text(
                    selectedTab == 0
                        ? selectedDate.formatted(
                            .dateTime.weekday(.wide)
                                .month(.abbreviated)
                                .day()
                        )
                        : "your task inbox"
                )
                .font(.system(size: 12))
                .foregroundStyle(Color(hex: "#BDA2AB"))

                Spacer()

                Text("\(remainingCount) remaining")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color(hex: "#DCA3B0"))
            }

            // MARK: - Tasks

            ScrollView {
                LazyVStack(spacing: 9) {
                    if displayedTasks.isEmpty {
                        emptyState
                    } else {
                        ForEach(displayedTasks) { task in
                            taskRow(task)
                        }
                    }
                }
            }
            .frame(maxHeight: 300)

            // MARK: - Add Task

            HStack(spacing: 10) {
                Image(systemName: "plus")
                    .foregroundStyle(Color(hex: "#D88A9C"))

                TextField(
                    "add a task...",
                    text: $newTaskTitle
                )
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: "#FFF1F3"))
                .onSubmit(addTask)

                Button(action: addTask) {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color(hex: "#FFF1F3"))
                        .frame(width: 27, height: 27)
                        .background(Color(hex: "#91475D"))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .disabled(
                    newTaskTitle.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty
                )
            }
            .padding(12)
            .background(Color(hex: "#34232D"))
            .clipShape(RoundedRectangle(cornerRadius: 11))

            HStack(spacing: 7) {
                Image(systemName: "calendar.badge.clock")
                Text("schedule these whenever you're ready")
            }
            .font(.system(size: 11))
            .foregroundStyle(Color(hex: "#A98A93"))
            .frame(maxWidth: .infinity)
        }
        .padding(18)
        .background(Color(hex: "#25151B"))
    }

    // MARK: - Tabs

    private func tabButton(
        _ title: String,
        index: Int
    ) -> some View {
        Button {
            selectedTab = index
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(
                    selectedTab == index
                        ? Color(hex: "#FFF1F3")
                        : Color(hex: "#BDA2AB")
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    selectedTab == index
                        ? Color(hex: "#74394D")
                        : Color(hex: "#34232D")
                )
                .clipShape(RoundedRectangle(cornerRadius: 9))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Task Row

    private func taskRow(
        _ task: UnscheduledTask
    ) -> some View {
        HStack(spacing: 11) {

            Button {
                store.toggleCompletion(id: task.id)
            } label: {
                Image(
                    systemName: task.isCompleted
                        ? "checkmark.circle.fill"
                        : "circle"
                )
                .font(.system(size: 18))
                .foregroundStyle(Color(hex: "#D88A9C"))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 5) {
                Text(task.title)
                    .font(.system(size: 13, weight: .medium))
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(
                        task.isCompleted
                            ? Color(hex: "#987E88")
                            : Color(hex: "#FFF1F3")
                    )

                if let label = tagName(for: task) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(tagColor(for: task))
                            .frame(width: 7, height: 7)

                        Text(label.lowercased())
                            .font(.system(size: 10))
                            .foregroundStyle(
                                Color(hex: "#BDA2AB")
                            )
                    }
                }
            }

            Spacer()

            Menu {
                if selectedTab == 0 {
                    Button("move to backlog") {
                        store.moveToBacklog(id: task.id)
                    }
                } else {
                    Button("move to selected day") {
                        store.moveToDay(
                            id: task.id,
                            date: selectedDate
                        )
                    }
                }

                Divider()

                Button("delete task", role: .destructive) {
                    store.delete(id: task.id)
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundStyle(Color(hex: "#A98A93"))
                    .frame(width: 24, height: 24)
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
        }
        .padding(12)
        .background(Color(hex: "#34232D"))
        .clipShape(RoundedRectangle(cornerRadius: 11))
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "tray")
                .font(.system(size: 24))
                .foregroundStyle(Color(hex: "#D88A9C"))

            Text("nothing here yet")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color(hex: "#FFF1F3"))

            Text("add a task to get started")
                .font(.system(size: 11))
                .foregroundStyle(Color(hex: "#A98A93"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }

    // MARK: - Tag Helpers

    private func tagName(
        for task: UnscheduledTask
    ) -> String? {
        guard let tagID = task.tagID,
              let tag = tagStore.tags.first(
                where: { $0.id == tagID }
              ) else {
            return nil
        }

        if let subtagID = task.subtagID,
           let subtag = tag.subtags.first(
                where: { $0.id == subtagID }
           ) {
            return subtag.name
        }

        return tag.name
    }

    private func tagColor(
        for task: UnscheduledTask
    ) -> Color {
        guard let tagID = task.tagID,
              let tag = tagStore.tags.first(
                where: { $0.id == tagID }
              ) else {
            return Color(hex: "#D88A9C")
        }

        if let subtagID = task.subtagID,
           let subtag = tag.subtags.first(
                where: { $0.id == subtagID }
           ) {
            return Color(hex: subtag.colorHex)
        }

        return tag.primaryColor
    }

    // MARK: - Add Task

    private func addTask() {
        let title = newTaskTitle.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !title.isEmpty else { return }

        store.add(
            title: title,
            assignedDate: selectedTab == 0
                ? selectedDate
                : nil
        )

        newTaskTitle = ""
    }
}
