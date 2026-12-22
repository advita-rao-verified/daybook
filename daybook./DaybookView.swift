//
//  DaybookView.swift
//  daybook.
//
//  Created by Advita Rao on 11/18/26.
//


import SwiftUI

struct DaybookView: View {
    @ObservedObject private var themeStore =
        DaybookThemeStore.shared
    @ObservedObject private var typographyStore =
        DaybookTypographyStore.shared

    // MARK: - Stores

    @StateObject private var store = TaskStore()
    @StateObject private var tagStore = TagStore()
    @StateObject private var unscheduledStore = UnscheduledTaskStore()

    // MARK: - Calendar State

    @State private var selectedDate = Date()
    @State private var mode: CalendarMode = .week

    @State private var editorRequest: EditorRequest?
    @State private var editingOccurrenceDate: Date?

    // MARK: - Navigation

    @State private var selectedSection: DaybookSection = .calendar
    @State private var sidebarExpanded = true

    // MARK: - Unscheduled Tasks

    @State private var showUnscheduledPanel = false

    // MARK: - Visible Days

    private var visibleDays: [Date] {
        switch mode {

        case .day:
            return [selectedDate]

        case .twoDays:
            return [
                selectedDate,
                selectedDate.addingDays(1)
            ]

        case .week:
            return (0..<7).map {
                selectedDate.monday.addingDays($0)
            }

        case .month:
            return []
        }
    }

    // MARK: - Main View

    var body: some View {
        HStack(spacing: 0) {

            DaybookSidebar(
                selectedSection: $selectedSection,
                isExpanded: $sidebarExpanded
            )

            Group {
                if selectedSection == .dashboard {
                    DashboardView(userName: "advita")

                } else if selectedSection == .calendar {
                    calendarContent

                } else if selectedSection == .tags {
                    TagsView(store: tagStore)

                } else if selectedSection == .insights {
                    InsightsView(
                        store: store,
                        tagStore: tagStore
                    )
                } else if selectedSection == .contentStudio {
                    ContentStudioView()
                } else if selectedSection == .customization {
                    CustomizationView()
                } else {
                    placeholderContent
                }
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
        }
        .background(
            Color(hex: themeStore.currentTheme.background)
        )
        .foregroundStyle(
            Color(hex: themeStore.currentTheme.pale)
        )
        .tint(
            Color(hex: themeStore.currentTheme.accent)
        )
        .preferredColorScheme(
            themeStore.currentTheme.isDark ? .dark : .light
        )
        .font(typographyStore.settings.bodyFont)

        // MARK: - Task Editor

        .sheet(item: $editorRequest) { request in
            TaskEditor(
                tagStore: tagStore,
                store: store,
                task: request.task,
                initialDate: selectedDate,
                occurrenceDate: request.task?.occurrenceDate,

                save: { updated in
                    store.save(updated)
                    closeEditor()
                },

                delete: { task in
                    if task.isParentTask {
                        store.deleteParent(task)
                    } else {
                        store.delete(task)
                    }
                    closeEditor()
                },

                deleteOccurrence: { task, date in
                    guard let original = store.tasks.first(
                        where: { $0.id == task.id }
                    ) else {
                        return
                    }

                    var occurrence = original
                    occurrence.occurrenceDate = date

                    store.deleteOccurrence(occurrence)
                    closeEditor()
                },

                cancel: {
                    closeEditor()
                }
            )
        }
    }

    // MARK: - Calendar Content

    private var calendarContent: some View {
        ZStack(alignment: .topTrailing) {

            // Original calendar
            VStack(spacing: 0) {

                header

                Rectangle()
                    .fill(Noir.grid)
                    .frame(height: 1)

                if mode == .month {
                    MonthCalendar(
                        date: selectedDate,
                        store: store,
                        selectDay: { day in
                            selectedDate = day
                            mode = .day
                        },
                        selectTask: openEditor
                    )

                } else {
                    CalendarTimeline(
                        days: visibleDays,
                        store: store,
                        tagStore: tagStore,
                        edit: openEditor
                    )
                }
            }

            // Floating unscheduled tasks panel
            if showUnscheduledPanel {
                UnscheduledFloatingPanel(
                    isPresented: $showUnscheduledPanel
                ) {
                    UnscheduledTasksView(
                        store: unscheduledStore,
                        tagStore: tagStore,
                        selectedDate: selectedDate
                    )
                }
                .padding(.top, 115)
                .padding(.trailing, 24)
                .zIndex(10)
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        .animation(
            .easeInOut(duration: 0.18),
            value: showUnscheduledPanel
        )
    }

    // MARK: - Placeholder Pages

    private var placeholderContent: some View {
        VStack(spacing: 16) {

            Image(systemName: selectedSection.icon)
                .font(.system(size: 35))
                .foregroundStyle(Noir.accent)

            Text(selectedSection.rawValue)
                .font(.system(
                    size: 28,
                    weight: .semibold
                ))

            Text("Coming soon to Daybook.")
                .font(.system(size: 13))
                .foregroundStyle(Noir.muted)
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 17) {

            HStack(spacing: 16) {

                Image(systemName: "calendar")
                    .foregroundStyle(Noir.accent)

                Text("noir.")
                    .font(.system(
                        size: 24,
                        weight: .semibold,
                        design: .rounded
                    ))

                Spacer()

                // MARK: - Unscheduled Button

                Button {
                    showUnscheduledPanel.toggle()
                } label: {
                    HStack(spacing: 8) {

                        Image(
                            systemName: "square.stack.3d.up"
                        )
                        .font(.system(size: 13))

                        Text("unscheduled")
                            .font(.system(
                                size: 12,
                                weight: .medium
                            ))
                    }
                    .foregroundStyle(
                        showUnscheduledPanel
                            ? Color(hex: "#FFF1F3")
                            : Noir.pale
                    )
                    .padding(.horizontal, 13)
                    .frame(height: 39)
                    .background(
                        showUnscheduledPanel
                            ? Color(hex: "#74394D")
                            : Noir.field
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 9)
                    )
                }
                .buttonStyle(.plain)
                .help("open unscheduled tasks")

                // MARK: - Today

                Button("Today") {
                    selectedDate = Date()
                }
                .buttonStyle(.plain)
                .padding(10)
                .background(Noir.field)
                .cornerRadius(9)

                // MARK: - Previous

                Button {
                    navigate(-1)
                } label: {
                    Image(systemName: "chevron.left")
                }
                .buttonStyle(.plain)

                // MARK: - Next

                Button {
                    navigate(1)
                } label: {
                    Image(systemName: "chevron.right")
                }
                .buttonStyle(.plain)

                // MARK: - Calendar Mode

                Picker("", selection: $mode) {
                    ForEach(
                        CalendarMode.allCases,
                        id: \.self
                    ) { option in
                        Text(option.rawValue)
                            .tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 295)

                // MARK: - Add Scheduled Task

                Button {
                    editingOccurrenceDate = nil
                    editorRequest = EditorRequest(task: nil)
                } label: {
                    Image(systemName: "plus")
                        .frame(width: 39, height: 39)
                        .background(Noir.accent)
                        .cornerRadius(10)
                }
                .buttonStyle(.plain)
            }

            // MARK: - Month Title

            HStack {

                Text(
                    selectedDate.formatted("MMMM yyyy")
                )
                .font(.system(
                    size: 29,
                    weight: .semibold
                ))

                Spacer()

                Text("\(store.tasks.count) tasks")
                    .font(.system(size: 12))
                    .foregroundStyle(Noir.muted)
            }
        }
        .padding(22)
    }

    // MARK: - Date Navigation

    private func navigate(_ direction: Int) {
        switch mode {

        case .day:
            selectedDate = selectedDate.addingDays(
                direction
            )

        case .twoDays:
            selectedDate = selectedDate.addingDays(
                direction * 2
            )

        case .week:
            selectedDate = selectedDate.addingDays(
                direction * 7
            )

        case .month:
            selectedDate = Calendar.current.date(
                byAdding: .month,
                value: direction,
                to: selectedDate
            ) ?? selectedDate
        }
    }

    // MARK: - Task Editor

    private func openEditor(_ task: CalendarTask) {

        let original = store.tasks.first {
            $0.id == task.id
        } ?? task

        var editableTask = original

        if original.repeatsWeekly {
            editableTask.occurrenceDate =
                task.occurrenceDate ?? task.start
        }

        editorRequest = EditorRequest(
            task: editableTask
        )
    }

    private func closeEditor() {
        editorRequest = nil
        editingOccurrenceDate = nil
    }
}
