//
//  mobileTaskEditor.swift
//  daybook.
//
//  Created by Advita Rao on 12/26/26.
//

import SwiftUI

struct MobileTaskEditor: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var taskStore: TaskStore

    @State private var title = ""
    @State private var notes = ""
    @State private var start: Date
    @State private var end: Date
    @State private var colorHex = "#B95760"
    @State private var taskType: CalendarTaskType = .planning
    @State private var repeatsWeekly = false
    @State private var repeatDays: Set<Int> = []

    private let colors = [
        "#B95760", "#96334E", "#D88C9A",
        "#A48AC9", "#638BD0", "#83A878",
        "#B98A65", "#C47651"
    ]

    init(selectedDate: Date) {
        let calendar = Calendar.current

        let startTime = calendar.date(
            bySettingHour: 9,
            minute: 0,
            second: 0,
            of: selectedDate
        ) ?? selectedDate

        _start = State(initialValue: startTime)
        _end = State(
            initialValue: startTime.addingTimeInterval(3600)
        )
    }

    private var canSave: Bool {
        !title.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
        && end > start
        && (!repeatsWeekly || !repeatDays.isEmpty)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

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
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)

                    sectionLabel("SCHEDULE")

                    VStack(spacing: 14) {
                        DatePicker(
                            "Starts",
                            selection: $start
                        )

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
                    .onChange(of: start) { _, newStart in
                        if end <= newStart {
                            end = newStart.addingTimeInterval(3600)
                        }
                    }

                    sectionLabel("REPEAT")

                    MobileRepeatPicker(
                        repeatsWeekly: $repeatsWeekly,
                        repeatDays: $repeatDays,
                        selectedDate: start
                    )
                    
                    sectionLabel("TASK COLOR")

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

                    Button {
                        saveTask()
                    } label: {
                        Text("Create Task")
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
                .padding(24)
            }
            .background(MobileColors.background)
            .foregroundStyle(MobileColors.pale)
            .navigationTitle("New Task")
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
        }
        .tint(MobileColors.accent)
        .preferredColorScheme(.dark)
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 10, weight: .semibold))
            .tracking(2)
            .foregroundStyle(MobileColors.muted)
    }

    private func saveTask() {

        guard canSave else { return }

        let task = CalendarTask(
            title: title.trimmingCharacters(
                in: .whitespacesAndNewlines
            ),
            start: start,
            end: end,
            colorHex: colorHex,
            notes: notes,
            taskType: taskType,
            repeatsWeekly: repeatsWeekly,
            repeatDays: repeatsWeekly ? repeatDays : []
        )

        taskStore.save(task)

        dismiss()
    }
}

#Preview {
    MobileTaskEditor(selectedDate: Date())
        .environmentObject(TaskStore())
}

