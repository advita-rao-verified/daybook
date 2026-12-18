//
//  ContentStudioView.swift
//  daybook.
//
//  Created by Advita Rao on 12/18/26.
//


import SwiftUI

struct ContentStudioView: View {

    @State private var selectedAccount = "byadvita"

    private let accounts = [
        "byadvita",
        "builtbyadvita"
    ]

    private let accent = Color(hex: "#B85C78")
    private let cardColor = Color(hex: "#241C22")

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {

                header

                accountSelector

                overviewCards

                upcomingSection

                Spacer(minLength: 30)
            }
            .padding(30)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Noir.background)
        .foregroundStyle(Noir.pale)
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 7) {
                Text("CONTENT STUDIO")
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(2.5)
                    .foregroundStyle(accent)

                Text("Your creative workspace.")
                    .font(.system(size: 29, weight: .semibold))

                Text("Plan, create, and publish your content.")
                    .font(.system(size: 13))
                    .foregroundStyle(Noir.muted)
            }

            Spacer()

            Button {
                // Post creation will be added next.
            } label: {
                Label("New Post", systemImage: "plus")
                    .font(.system(size: 12, weight: .semibold))
                    .padding(.horizontal, 17)
                    .frame(height: 39)
                    .background(Noir.accent)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 10)
                    )
            }
            .buttonStyle(.plain)
            .disabled(true)
            .help("Post creation is coming next")
        }
    }

    // MARK: - Accounts

    private var accountSelector: some View {
        HStack(spacing: 10) {
            ForEach(accounts, id: \.self) { account in
                Button {
                    selectedAccount = account
                } label: {
                    Text("@\(account)")
                        .font(.system(
                            size: 12,
                            weight: selectedAccount == account
                                ? .semibold : .medium
                        ))
                        .foregroundStyle(
                            selectedAccount == account
                                ? Noir.pale : Noir.muted
                        )
                        .padding(.horizontal, 16)
                        .frame(height: 35)
                        .background(
                            selectedAccount == account
                                ? Noir.accent.opacity(0.25)
                                : Noir.field
                        )
                        .clipShape(Capsule())
                        .overlay {
                            Capsule()
                                .stroke(
                                    selectedAccount == account
                                        ? accent : Color.clear,
                                    lineWidth: 1
                                )
                        }
                }
                .buttonStyle(.plain)
            }

            Spacer()
        }
    }

    // MARK: - Overview

    private var overviewCards: some View {
        HStack(spacing: 14) {
            overviewCard(
                title: "Ideas",
                count: "0",
                icon: "lightbulb"
            )

            overviewCard(
                title: "In Progress",
                count: "0",
                icon: "pencil.line"
            )

            overviewCard(
                title: "Scheduled",
                count: "0",
                icon: "calendar"
            )

            overviewCard(
                title: "Published",
                count: "0",
                icon: "checkmark.circle"
            )
        }
    }

    private func overviewCard(
        title: String,
        count: String,
        icon: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 17))
                .foregroundStyle(accent)

            Text(count)
                .font(.system(size: 28, weight: .semibold))

            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(Noir.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 13))
    }

    // MARK: - Upcoming Content

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Upcoming Content")
                    .font(.system(size: 18, weight: .semibold))

                Spacer()

                Text("Calendar coming soon")
                    .font(.system(size: 11))
                    .foregroundStyle(Noir.muted)
            }

            VStack(spacing: 12) {
                Image(systemName: "square.stack.3d.up")
                    .font(.system(size: 29))
                    .foregroundStyle(accent)

                Text("Your content journey starts here.")
                    .font(.system(size: 15, weight: .medium))

                Text(
                    "Your scheduled posts will appear here once we add content creation."
                )
                .font(.system(size: 12))
                .foregroundStyle(Noir.muted)
                .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 55)
            .background(cardColor)
            .clipShape(RoundedRectangle(cornerRadius: 13))
        }
    }
}
