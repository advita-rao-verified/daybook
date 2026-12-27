//
//  mobileTaskDetail.swift
//  daybook.
//
//  Created by Advita Rao on 12/26/26.
//

import SwiftUI

struct MobileTaskDetail: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var taskStore: TaskStore
    
    let task: CalendarTask

    @State private var title: String
    @State private var notes: String
    @State private var start: Date
    @State private var end: Date
    @State private var colorHex: String
    @State private var taskType: CalendarTaskType
    @State private var showDeleteConfirmation = false
    

    private let colors = [
        "#B95760", "#96334E", "#D88C9A",
        "#A48AC9", "#638BD0", "#83A878",
        "#B98A65", "#C47651"
    ]

    init(task: CalendarTask) {
        self.task = task

        _title = State(initialValue: task.title)
        _notes = State(initialValue: task.notes)
        _start = State(initialValue: task.start)
        _end = State(initialValue: task.end)
        _colorHex = State(initialValue: task.colorHex)
        _taskType = State(initialValue: task.taskType)
    }

    private var canSave: Bool {
        !title.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty && end > start
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    taskPreview

                    sectionLabel("DETAILS")

                    VStack(spacing: 12) {
                        TextField("Task name", text: $title)
                            .font(.system(size: 19, weight: .medium))

                        Divider()

                        TextField(
                            "Add notes...",
                            text: $notes,
                            axis: .vertical
                        )
                        .lineLimit(3...6)
                        .font(.system(size: 14))
                    }
                    .padding(16)
                    .background(
                        MobileColors.surface,
                        in: RoundedRectangle(cornerRadius: 14)
                    )

                    sectionLabel("TASK TYPE")

                    Picker("Task type", selection: $taskType) {
                        ForEach(
                            CalendarTaskType.allCases,
                            id: \.self
                        ) { type in
                            Text(type.rawValue)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.segmented)

                    sectionLabel("SCHEDULE")

                    VStack(spacing: 14) {
                        DatePicker("Starts", selection: $start)

                        Divider()

                        DatePicker(
                            "Ends",
                            selection: $end,
                            in: start...
                        )
                    }
                    .font(.system(size: 14))
                    .padding(16)
                    .background(
                        MobileColors.surface,
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                    .disabled(task.repeatsWeekly)
                    .onChange(of: start) { _, newStart in
                        if end <= newStart {
                            end = newStart.addingTimeInterval(3600)
                        }
                    }

                    if task.repeatsWeekly {
                        Text(
                            "Schedule editing for recurring tasks will be available in a later update."
                        )
                        .font(.system(size: 12))
                        .foregroundStyle(MobileColors.muted)
                    }

                    sectionLabel("TASK COLOR")

                    colorPicker

                    saveButton

                    deleteButton
                }
                .padding(24)
            }
            .background(MobileColors.background)
            .foregroundStyle(MobileColors.pale)
            .navigationTitle("Edit Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(MobileColors.muted)
                }
            }
            .toolbarBackground(
                MobileColors.background,
                for: .navigationBar
            )
            .toolbarBackground(.visible, for: .navigationBar)
            .confirmationDialog(
                "Delete Task?",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                if task.repeatsWeekly {

                    Button(
                        "Delete This Occurrence",
                        role: .destructive
                    ) {
                        taskStore.deleteOccurrence(task)
                        dismiss()
                    }

                    Button(
                        "Delete Entire Series",
                        role: .destructive
                    ) {
                        taskStore.delete(task)
                        dismiss()
                    }

                } else {

                    Button("Delete Task", role: .destructive) {
                        if task.isParentTask {
                            taskStore.deleteParent(task)
                        } else {
                            taskStore.delete(task)
                        }

                        dismiss()
                    }
                }

                Button("Cancel", role: .cancel) {}
            }
        }
        .tint(MobileColors.accent)
        .preferredColorScheme(.dark)
    }

    // MARK: - Task Preview

    private var taskPreview: some View {
        HStack(spacing: 12) {

            RoundedRectangle(cornerRadius: 3)
                .fill(Color(hex: colorHex))
                .frame(width: 5)

            VStack(alignment: .leading, spacing: 8) {

                Text(title.isEmpty ? "Untitled Task" : title)
                    .font(.system(size: 22, weight: .semibold))

                Text(
                    "\(start.formatted(.dateTime.hour().minute())) – \(end.formatted(.dateTime.hour().minute()))"
                )
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: colorHex))

                if task.repeatsWeekly {
                    Label("Repeating task", systemImage: "repeat")
                        .font(.system(size: 11))
                        .foregroundStyle(MobileColors.muted)
                }
            }

            Spacer()
        }
        .padding(16)
        .background(
            Color(hex: colorHex).opacity(0.15),
            in: RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - Color Picker

    private var colorPicker: some View {
        LazyVGrid(
            columns: Array(
                repeating: GridItem(.flexible()),
                count: 4
            ),
            spacing: 16
        ) {
            ForEach(colors, id: \.self) { hex in

                Button {
                    colorHex = hex
                } label: {
                    Circle()
                        .fill(Color(hex: hex))
                        .frame(width: 44, height: 44)
                        .overlay {
                            if colorHex == hex {
                                Image(systemName: "checkmark")
                                    .font(.system(
                                        size: 16,
                                        weight: .semibold
                                    ))
                                    .foregroundStyle(.white)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(
            MobileColors.surface,
            in: RoundedRectangle(cornerRadius: 14)
        )
    }

    // MARK: - Save Button

    private var saveButton: some View {
        Button {
            saveChanges()
        } label: {
            Text(
                task.repeatsWeekly
                ? "Save Series Changes"
                : "Save Changes"
            )
            .font(.system(size: 16, weight: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundStyle(.white)
            .background(
                MobileColors.accent,
                in: RoundedRectangle(cornerRadius: 12)
            )
            .opacity(canSave ? 1 : 0.4)
        }
        .disabled(!canSave)
        .buttonStyle(.plain)
    }

    // MARK: - Delete Button

    private var deleteButton: some View {
        Button {
            showDeleteConfirmation = true
        } label: {
            Label("Delete Task", systemImage: "trash")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.red)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Color.red.opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 12)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 10, weight: .semibold))
            .tracking(2)
            .foregroundStyle(MobileColors.muted)
    }

    private func saveChanges() {
        guard canSave else { return }

        guard var updated = taskStore.tasks.first(
            where: { $0.id == task.id }
        ) else {
            return
        }

        updated.title = title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        updated.notes = notes
        updated.colorHex = colorHex
        updated.taskType = taskType

        if !updated.repeatsWeekly {
            updated.start = start
            updated.end = end
        }

        taskStore.save(updated)
        dismiss()
    }
}
