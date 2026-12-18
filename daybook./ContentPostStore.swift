//
//  ContentPostStore.swift
//  daybook.
//
//  Created by Advita Rao on 12/18/26.
//



import SwiftUI

struct ContentStudioView: View {
    @StateObject private var postStore = ContentPostStore()
    @State private var selectedAccount = "byadvita"
    @State private var editingPost: ContentPost?
    @State private var showingNewPost = false

    private let accounts = ["byadvita", "builtbyadvita"]
    private let accent = Color(hex: "#B85C78")
    private let cardColor = Color(hex: "#241C22")

    private var accountPosts: [ContentPost] {
        postStore.posts.filter {
            $0.account == selectedAccount
        }
    }

    private var upcomingPosts: [ContentPost] {
        accountPosts
            .filter {
                $0.hasPublishDate && $0.status != .published
            }
            .sorted {
                $0.publishDate < $1.publishDate
            }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                header
                accountSelector
                overviewCards
                upcomingSection
                allPostsSection
            }
            .padding(30)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
        .background(Noir.background)
        .foregroundStyle(Noir.pale)
        .sheet(isPresented: $showingNewPost) {
            ContentPostEditor(
                post: ContentPost(account: selectedAccount),
                onSave: {
                    postStore.save($0)
                    showingNewPost = false
                },
                onCancel: {
                    showingNewPost = false
                }
            )
        }
        .sheet(item: $editingPost) { post in
            ContentPostEditor(
                post: post,
                onSave: {
                    postStore.save($0)
                    editingPost = nil
                },
                onCancel: {
                    editingPost = nil
                },
                onDelete: {
                    postStore.delete($0)
                    editingPost = nil
                }
            )
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 7) {
                Text("CONTENT STUDIO")
                    .font(.system(
                        size: 10,
                        weight: .semibold
                    ))
                    .tracking(2.5)
                    .foregroundStyle(accent)

                Text("Your creative workspace.")
                    .font(.system(
                        size: 29,
                        weight: .semibold
                    ))

                Text("Plan, create, and publish your content.")
                    .font(.system(size: 13))
                    .foregroundStyle(Noir.muted)
            }

            Spacer()

            Button {
                showingNewPost = true
            } label: {
                Label("New Post", systemImage: "plus")
                    .font(.system(
                        size: 12,
                        weight: .semibold
                    ))
                    .padding(.horizontal, 17)
                    .frame(height: 39)
                    .background(Noir.accent)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 10)
                    )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Account Selector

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
                                        ? accent : .clear,
                                    lineWidth: 1
                                )
                        }
                }
                .buttonStyle(.plain)
            }

            Spacer()
        }
    }

    // MARK: - Dashboard Cards

    private var overviewCards: some View {
        HStack(spacing: 14) {
            overviewCard(
                "Ideas",
                count: accountPosts.filter {
                    $0.status == .idea
                }.count,
                icon: "lightbulb"
            )

            overviewCard(
                "In Progress",
                count: accountPosts.filter {
                    [.scripting, .filming, .editing]
                        .contains($0.status)
                }.count,
                icon: "pencil.line"
            )

            overviewCard(
                "Scheduled",
                count: accountPosts.filter {
                    $0.status == .scheduled
                }.count,
                icon: "calendar"
            )

            overviewCard(
                "Published",
                count: accountPosts.filter {
                    $0.status == .published
                }.count,
                icon: "checkmark.circle"
            )
        }
    }

    private func overviewCard(
        _ title: String,
        count: Int,
        icon: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 17))
                .foregroundStyle(accent)

            Text("\(count)")
                .font(.system(
                    size: 28,
                    weight: .semibold
                ))

            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(Noir.muted)
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
        .padding(18)
        .background(cardColor)
        .clipShape(
            RoundedRectangle(cornerRadius: 13)
        )
    }

    // MARK: - Upcoming Content

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Upcoming Content")
                .font(.system(
                    size: 18,
                    weight: .semibold
                ))

            if upcomingPosts.isEmpty {
                emptyState(
                    "No scheduled dates yet",
                    subtitle: "Add a publish date to a post to see it here."
                )
            } else {
                VStack(spacing: 9) {
                    ForEach(upcomingPosts) { post in
                        postRow(post)
                    }
                }
            }
        }
    }

    // MARK: - All Content

    private var allPostsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("All Content")
                    .font(.system(
                        size: 18,
                        weight: .semibold
                    ))

                Spacer()

                Text("\(accountPosts.count) posts")
                    .font(.system(size: 12))
                    .foregroundStyle(Noir.muted)
            }

            if accountPosts.isEmpty {
                emptyState(
                    "Your content journey starts here.",
                    subtitle: "Click New Post to save your first idea."
                )
            } else {
                VStack(spacing: 9) {
                    ForEach(
                        accountPosts.sorted {
                            $0.createdAt > $1.createdAt
                        }
                    ) { post in
                        postRow(post)
                    }
                }
            }
        }
    }

    // MARK: - Post Row

    private func postRow(
        _ post: ContentPost
    ) -> some View {
        Button {
            editingPost = post
        } label: {
            HStack(spacing: 13) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(accent)
                    .frame(width: 4, height: 38)

                VStack(alignment: .leading, spacing: 5) {
                    Text(post.title)
                        .font(.system(
                            size: 13,
                            weight: .semibold
                        ))
                        .foregroundStyle(Noir.pale)

                    Text(
                        "\(post.platform.rawValue) · \(post.format.rawValue)"
                    )
                    .font(.system(size: 11))
                    .foregroundStyle(Noir.muted)
                }

                Spacer()

                if post.hasPublishDate {
                    Text(
                        post.publishDate.formatted(
                            date: .abbreviated,
                            time: .omitted
                        )
                    )
                    .font(.system(size: 11))
                    .foregroundStyle(Noir.muted)
                }

                Text(post.status.rawValue)
                    .font(.system(
                        size: 11,
                        weight: .medium
                    ))
                    .foregroundStyle(accent)
            }
            .padding(14)
            .background(cardColor)
            .clipShape(
                RoundedRectangle(cornerRadius: 11)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Empty State

    private func emptyState(
        _ title: String,
        subtitle: String
    ) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "square.stack.3d.up")
                .font(.system(size: 29))
                .foregroundStyle(accent)

            Text(title)
                .font(.system(
                    size: 15,
                    weight: .medium
                ))

            Text(subtitle)
                .font(.system(size: 12))
                .foregroundStyle(Noir.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 45)
        .background(cardColor)
        .clipShape(
            RoundedRectangle(cornerRadius: 13)
        )
    }
}

// MARK: - Content Post Editor

private struct ContentPostEditor: View {
    @State private var post: ContentPost

    let onSave: (ContentPost) -> Void
    let onCancel: () -> Void

    var onDelete: ((ContentPost) -> Void)? = nil

    private let accent = Color(hex: "#B85C78")

    init(
        post: ContentPost,
        onSave: @escaping (ContentPost) -> Void,
        onCancel: @escaping () -> Void,
        onDelete: ((ContentPost) -> Void)? = nil
    ) {
        _post = State(initialValue: post)
        self.onSave = onSave
        self.onCancel = onCancel
        self.onDelete = onDelete
    }

    private var isValid: Bool {
        !post.title.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        VStack(
                            alignment: .leading,
                            spacing: 5
                        ) {
                            Text("Content Post")
                                .font(.system(
                                    size: 24,
                                    weight: .semibold
                                ))

                            Text("From first idea to published post.")
                                .font(.system(size: 12))
                                .foregroundStyle(Noir.muted)
                        }

                        Spacer()

                        Button(action: onCancel) {
                            Image(systemName: "xmark")
                        }
                        .buttonStyle(.plain)
                    }

                    // MARK: Title

                    labeledField("POST TITLE") {
                        TextField(
                            "What's the content idea?",
                            text: $post.title
                        )
                        .textFieldStyle(.roundedBorder)
                    }

                    // MARK: Account

                    labeledField("ACCOUNT") {
                        Picker(
                            "Account",
                            selection: $post.account
                        ) {
                            Text("@byadvita")
                                .tag("byadvita")

                            Text("@builtbyadvita")
                                .tag("builtbyadvita")
                        }
                        .labelsHidden()
                    }

                    // MARK: Platform & Format

                    HStack(spacing: 12) {
                        labeledField("PLATFORM") {
                            Picker(
                                "Platform",
                                selection: $post.platform
                            ) {
                                ForEach(
                                    ContentPlatform.allCases
                                ) { platform in
                                    Text(platform.rawValue)
                                        .tag(platform)
                                }
                            }
                            .labelsHidden()
                        }

                        labeledField("FORMAT") {
                            Picker(
                                "Format",
                                selection: $post.format
                            ) {
                                ForEach(
                                    ContentFormat.allCases
                                ) { format in
                                    Text(format.rawValue)
                                        .tag(format)
                                }
                            }
                            .labelsHidden()
                        }
                    }

                    // MARK: Status

                    labeledField("PRODUCTION STATUS") {
                        Picker(
                            "Status",
                            selection: $post.status
                        ) {
                            ForEach(
                                ContentStatus.allCases
                            ) { status in
                                Text(status.rawValue)
                                    .tag(status)
                            }
                        }
                        .labelsHidden()
                    }

                    // MARK: Publish Date

                    Toggle(
                        "Set publishing date",
                        isOn: $post.hasPublishDate
                    )
                    .tint(accent)

                    if post.hasPublishDate {
                        DatePicker(
                            "Publish on",
                            selection: $post.publishDate,
                            displayedComponents: [
                                .date,
                                .hourAndMinute
                            ]
                        )
                    }

                    // MARK: Hook

                    labeledField("HOOK") {
                        TextField(
                            "Opening line or idea",
                            text: $post.hook
                        )
                        .textFieldStyle(.roundedBorder)
                    }

                    // MARK: Caption

                    labeledField("CAPTION") {
                        TextEditor(text: $post.caption)
                            .frame(height: 90)
                            .scrollContentBackground(.hidden)
                            .padding(8)
                            .background(Noir.field)
                            .clipShape(
                                RoundedRectangle(
                                    cornerRadius: 9
                                )
                            )
                    }

                    // MARK: Notes & Script

                    labeledField("NOTES / SCRIPT") {
                        TextEditor(text: $post.notes)
                            .frame(height: 110)
                            .scrollContentBackground(.hidden)
                            .padding(8)
                            .background(Noir.field)
                            .clipShape(
                                RoundedRectangle(
                                    cornerRadius: 9
                                )
                            )
                    }
                }
                .padding(25)
            }

            Divider()

            // MARK: Footer

            HStack {
                if let onDelete {
                    Button(
                        "Delete Post",
                        role: .destructive
                    ) {
                        onDelete(post)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.red)
                }

                Spacer()

                Button(
                    "Cancel",
                    action: onCancel
                )
                .buttonStyle(.plain)

                Button("Save Post") {
                    post.title = post.title.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )

                    onSave(post)
                }
                .disabled(!isValid)
                .buttonStyle(.borderedProminent)
                .tint(accent)
            }
            .padding(20)
        }
        .frame(width: 540, height: 700)
        .background(Noir.surface)
        .foregroundStyle(Noir.pale)
        .preferredColorScheme(.dark)
    }

    // MARK: - Label Helper

    private func labeledField<Content: View>(
        _ label: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(
                    size: 10,
                    weight: .semibold
                ))
                .tracking(1.3)
                .foregroundStyle(Noir.muted)

            content()
        }
        .frame(
            maxWidth: .infinity,
            alignment: .leading
        )
    }
}
