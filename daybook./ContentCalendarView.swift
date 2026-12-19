//
//  ContentCalendarView.swift
//  daybook.
//
//  Created by Advita Rao on 12/18/26.
//


import SwiftUI

struct ContentCalendarView: View {
    let posts: [ContentPost]
    let onSelectDate: (Date) -> Void
    let onSelectPost: (ContentPost) -> Void

    @State private var displayedMonth = Calendar.current.startOfDay(
        for: Date()
    )

    private let calendar = Calendar.current
    private let accent = Color(hex: "#B85C78")
    private let surface = Color(hex: "#241C22")

    private let weekdays = [
        "Sun", "Mon", "Tue", "Wed",
        "Thu", "Fri", "Sat"
    ]

    private var monthTitle: String {
        displayedMonth.formatted(
            .dateTime.month(.wide).year()
        )
    }

    private var monthDays: [Date?] {
        guard
            let month = calendar.dateInterval(
                of: .month,
                for: displayedMonth
            ),
            let dayRange = calendar.range(
                of: .day,
                in: .month,
                for: displayedMonth
            )
        else {
            return []
        }

        let firstWeekday = calendar.component(
            .weekday,
            from: month.start
        )

        let leading = (firstWeekday - calendar.firstWeekday + 7) % 7

        var days: [Date?] = Array(
            repeating: nil,
            count: leading
        )

        for day in dayRange {
            if let date = calendar.date(
                byAdding: .day,
                value: day - 1,
                to: month.start
            ) {
                days.append(date)
            }
        }

        while days.count % 7 != 0 {
            days.append(nil)
        }

        return days
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Content Calendar")
                        .font(.system(
                            size: 19,
                            weight: .semibold
                        ))

                    Text("Your publishing schedule, at a glance.")
                        .font(.system(size: 12))
                        .foregroundStyle(Noir.muted)
                }

                Spacer()

                Button("Today") {
                    withAnimation {
                        displayedMonth = Date()
                    }
                }
                .buttonStyle(.bordered)

                monthButton(
                    "chevron.left",
                    offset: -1
                )

                Text(monthTitle)
                    .font(.system(
                        size: 14,
                        weight: .semibold
                    ))
                    .frame(minWidth: 145)

                monthButton(
                    "chevron.right",
                    offset: 1
                )
            }

            LazyVGrid(
                columns: Array(
                    repeating: GridItem(
                        .flexible(),
                        spacing: 7
                    ),
                    count: 7
                ),
                spacing: 7
            ) {
                ForEach(0..<7, id: \.self) { index in
                    Text(
                        weekdays[
                            (index + calendar.firstWeekday - 1) % 7
                        ]
                    )
                    .font(.system(
                        size: 10,
                        weight: .semibold
                    ))
                    .foregroundStyle(Noir.muted)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 4)
                }

                ForEach(
                    Array(monthDays.enumerated()),
                    id: \.offset
                ) { _, date in
                    if let date {
                        dayCell(date)
                    } else {
                        Color.clear
                            .frame(minHeight: 105)
                    }
                }
            }
        }
        .padding(20)
        .background(surface)
        .clipShape(
            RoundedRectangle(cornerRadius: 15)
        )
    }

    private func monthButton(
        _ symbol: String,
        offset: Int
    ) -> some View {
        Button {
            if let next = calendar.date(
                byAdding: .month,
                value: offset,
                to: displayedMonth
            ) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    displayedMonth = next
                }
            }
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .frame(width: 29, height: 29)
                .background(Noir.field)
                .clipShape(
                    RoundedRectangle(cornerRadius: 7)
                )
        }
        .buttonStyle(.plain)
    }

    private func postsForDate(
        _ date: Date
    ) -> [ContentPost] {
        posts.filter {
            $0.hasPublishDate &&
            calendar.isDate(
                $0.publishDate,
                inSameDayAs: date
            )
        }
        .sorted {
            $0.publishDate < $1.publishDate
        }
    }

    private func dayCell(
        _ date: Date
    ) -> some View {
        let dayPosts = postsForDate(date)
        let isToday = calendar.isDateInToday(date)

        return VStack(alignment: .leading, spacing: 6) {
            Button {
                onSelectDate(date)
            } label: {
                HStack {
                    Text(
                        "\(calendar.component(.day, from: date))"
                    )
                    .font(.system(
                        size: 12,
                        weight: isToday ? .bold : .medium
                    ))
                    .foregroundStyle(
                        isToday ? accent : Noir.pale
                    )

                    Spacer()

                    Image(systemName: "plus")
                        .font(.system(size: 9))
                        .foregroundStyle(Noir.muted)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Create a post on this date")

            ForEach(dayPosts.prefix(3)) { post in
                Button {
                    onSelectPost(post)
                } label: {
                    VStack(
                        alignment: .leading,
                        spacing: 3
                    ) {
                        Text(post.title)
                            .font(.system(
                                size: 10,
                                weight: .semibold
                            ))
                            .lineLimit(1)

                        Text(post.platform.rawValue)
                            .font(.system(size: 9))
                            .opacity(0.75)
                    }
                    .foregroundStyle(Noir.pale)
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    .padding(6)
                    .background(
                        accent.opacity(0.35)
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius: 6)
                    )
                }
                .buttonStyle(.plain)
            }

            if dayPosts.count > 3 {
                Text("+\(dayPosts.count - 3) more")
                    .font(.system(size: 9))
                    .foregroundStyle(Noir.muted)
            }

            Spacer(minLength: 0)
        }
        .padding(9)
        .frame(
            maxWidth: .infinity,
            minHeight: 105,
            alignment: .topLeading
        )
        .background(
            isToday
                ? Noir.accent.opacity(0.15)
                : Noir.field
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 9)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 9)
                .stroke(
                    isToday
                        ? accent.opacity(0.7)
                        : Noir.grid,
                    lineWidth: 1
                )
        }
    }
}

