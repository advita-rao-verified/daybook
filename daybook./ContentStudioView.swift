//
//  ContentStudioView.swift
//  daybook.
//
//  Created by Advita Rao on 12/18/26.
//


import SwiftUI

struct ContentStudioView: View {
    @StateObject private var accountStore = CreatorAccountStore()
    @StateObject private var postStore = ContentPostStore()

    @State private var selectedAccountID: UUID?
    @State private var editingAccount: CreatorAccount?
    @State private var showingNewAccount = false
    @State private var showingNewPost = false
    @State private var newPostDate: Date?
    @State private var editingPost: ContentPost?
    @State private var accountToDelete: CreatorAccount?

    private let accent = Color(hex: "#B85C78")
    private let cardColor = Color(hex: "#241C22")

    private var selectedAccount: CreatorAccount? {
        accountStore.accounts.first { $0.id == selectedAccountID }
    }

    private var accountPosts: [ContentPost] {
        guard let account = selectedAccount else { return [] }

        return postStore.posts.filter {
            $0.account == account.id.uuidString ||
            $0.account == account.username
        }
    }

    private var upcomingPosts: [ContentPost] {
        accountPosts
            .filter { $0.hasPublishDate && $0.status != .published }
            .sorted { $0.publishDate < $1.publishDate }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 27) {
                header
                accountSelector

                if selectedAccount == nil {
                    emptyState(
                        icon: "person.crop.circle.badge.plus",
                        title: "Your studio starts here.",
                        subtitle: "Add a creator account to start planning content."
                    )
                } else {
                    overviewCards

                    ContentCalendarView(
                        posts: accountPosts,
                        onSelectDate: { date in
                            newPostDate = date
                            showingNewPost = true
                        },
                        onSelectPost: { post in
                            editingPost = post
                        }
                    )

                    upcomingSection
                    allPostsSection
                }            }
            .padding(30)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Noir.background)
        .foregroundStyle(Noir.pale)
        .onAppear {
            if selectedAccountID == nil {
                selectedAccountID = accountStore.accounts.first?.id
            }
        }
        .sheet(isPresented: $showingNewAccount) {
            CreatorAccountEditor(
                account: CreatorAccount(
                    username: "",
                    platform: .instagram
                ),
                onSave: { account in
                    accountStore.save(account)
                    selectedAccountID = account.id
                    showingNewAccount = false
                },
                onCancel: { showingNewAccount = false }
            )
        }
        .sheet(item: $editingAccount) { account in
            CreatorAccountEditor(
                account: account,
                onSave: { updated in
                    // Preserve the link to older username-based posts.
                    for post in postStore.posts where post.account == account.username {
                        var migrated = post
                        migrated.account = account.id.uuidString
                        postStore.save(migrated)
                    }

                    accountStore.save(updated)
                    editingAccount = nil
                },
                onCancel: { editingAccount = nil }
            )
        }
        .sheet(isPresented: $showingNewPost, onDismiss: {
            newPostDate = nil
        }) {
            if let account = selectedAccount {
                ContentStudioPostEditor(
                    post: ContentPost(
                        account: account.id.uuidString,
                        platform: account.platform,
                        publishDate: newPostDate ?? Date(),
                        hasPublishDate: newPostDate != nil
                    ),
                    onSave: { post in
                        postStore.save(post)
                        showingNewPost = false
                    },
                    onCancel: {
                        showingNewPost = false
                    }
                )
            }
        }

        .sheet(item: $editingPost) { post in
            ContentStudioPostEditor(
                post: post,
                onSave: {
                    postStore.save($0)
                    editingPost = nil
                },
                onCancel: { editingPost = nil },
                onDelete: {
                    postStore.delete($0)
                    editingPost = nil
                }
            )
        }
        .alert(
            "Delete creator account?",
            isPresented: Binding(
                get: { accountToDelete != nil },
                set: { if !$0 { accountToDelete = nil } }
            )
        ) {
            Button("Cancel", role: .cancel) {
                accountToDelete = nil
            }
            Button("Delete", role: .destructive) {
                guard let account = accountToDelete else { return }

                for post in postStore.posts where
                    post.account == account.id.uuidString ||
                    post.account == account.username {
                    postStore.delete(post)
                }

                accountStore.delete(account)
                selectedAccountID = accountStore.accounts.first?.id
                accountToDelete = nil
            }
        } message: {
            Text("This also permanently deletes all posts for this account.")
        }
    }

    // MARK: Header

    private var header: some View {
        HStack {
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
                showingNewPost = true
            } label: {
                Label("New Post", systemImage: "plus")
                    .font(.system(size: 12, weight: .semibold))
                    .padding(.horizontal, 17)
                    .frame(height: 39)
                    .background(Noir.accent)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .buttonStyle(.plain)
            .disabled(selectedAccount == nil)
            
            
            Button {
                CreatorNotesWindow.shared.show()
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "square.and.pencil")

                    Text("Notes")
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color(hex: "#96334E"))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)

        }
    }

    // MARK: Accounts

    private var accountSelector: some View {
        HStack(spacing: 10) {
            ForEach(accountStore.accounts) { account in
                Button {
                    selectedAccountID = account.id
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "person.crop.circle")
                        Text("@\(account.username)")
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(
                        selectedAccountID == account.id
                            ? Noir.pale : Noir.muted
                    )
                    .padding(.horizontal, 14)
                    .frame(height: 36)
                    .background(
                        selectedAccountID == account.id
                            ? Noir.accent.opacity(0.25)
                            : Noir.field
                    )
                    .clipShape(Capsule())
                    .overlay {
                        Capsule()
                            .stroke(
                                selectedAccountID == account.id
                                    ? accent : .clear,
                                lineWidth: 1
                            )
                    }
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button("Edit Account") {
                        editingAccount = account
                    }
                    Button("Delete Account", role: .destructive) {
                        accountToDelete = account
                    }
                }
            }

            Button {
                showingNewAccount = true
            } label: {
                Label("Add Account", systemImage: "plus")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(accent)
                    .padding(.horizontal, 13)
                    .frame(height: 36)
                    .background(Noir.field)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Spacer()
        }
    }

    // MARK: Overview

    private var overviewCards: some View {
        HStack(spacing: 14) {
            overviewCard(
                "Ideas",
                count: accountPosts.filter { $0.status == .idea }.count,
                icon: "lightbulb"
            )

            overviewCard(
                "In Progress",
                count: accountPosts.filter {
                    [.scripting, .filming, .editing].contains($0.status)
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

    // MARK: Upcoming

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Upcoming Content")
                .font(.system(size: 18, weight: .semibold))

            if upcomingPosts.isEmpty {
                emptyState(
                    icon: "calendar",
                    title: "Nothing scheduled yet.",
                    subtitle: "Give a post a publishing date to see it here."
                )
            } else {
                ForEach(upcomingPosts) { post in
                    postRow(post)
                }
            }
        }
    }

    // MARK: All Posts

    private var allPostsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("All Content")
                    .font(.system(size: 18, weight: .semibold))

                Spacer()

                Text("\(accountPosts.count) posts")
                    .font(.system(size: 12))
                    .foregroundStyle(Noir.muted)
            }

            if accountPosts.isEmpty {
                emptyState(
                    icon: "square.stack.3d.up",
                    title: "No posts yet.",
                    subtitle: "Create your first idea with New Post."
                )
            } else {
                ForEach(
                    accountPosts.sorted { $0.createdAt > $1.createdAt }
                ) { post in
                    postRow(post)
                }
            }
        }
    }

    private func postRow(_ post: ContentPost) -> some View {
        Button {
            editingPost = post
        } label: {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(accent)
                    .frame(width: 4, height: 36)

                VStack(alignment: .leading, spacing: 5) {
                    Text(post.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Noir.pale)

                    Text("\(post.platform.rawValue) · \(post.format.rawValue)")
                        .font(.system(size: 11))
                        .foregroundStyle(Noir.muted)
                }

                Spacer()

                if post.hasPublishDate {
                    Text(post.publishDate.formatted(
                        date: .abbreviated,
                        time: .omitted
                    ))
                    .font(.system(size: 11))
                    .foregroundStyle(Noir.muted)
                }

                Text(post.status.rawValue)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(accent)
            }
            .padding(14)
            .background(cardColor)
            .clipShape(RoundedRectangle(cornerRadius: 11))
        }
        .buttonStyle(.plain)
    }

    private func emptyState(
        icon: String,
        title: String,
        subtitle: String
    ) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 29))
                .foregroundStyle(accent)

            Text(title)
                .font(.system(size: 15, weight: .medium))

            Text(subtitle)
                .font(.system(size: 12))
                .foregroundStyle(Noir.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 45)
        .background(cardColor)
        .clipShape(RoundedRectangle(cornerRadius: 13))
    }
}

// MARK: - Creator Account Editor

private struct CreatorAccountEditor: View {
    @State private var account: CreatorAccount

    let onSave: (CreatorAccount) -> Void
    let onCancel: () -> Void

    init(
        account: CreatorAccount,
        onSave: @escaping (CreatorAccount) -> Void,
        onCancel: @escaping () -> Void
    ) {
        _account = State(initialValue: account)
        self.onSave = onSave
        self.onCancel = onCancel
    }

    private var cleanUsername: String {
        account.username
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "@", with: "")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Creator Account")
                .font(.system(size: 23, weight: .semibold))

            Text("Add an account to organize your content.")
                .foregroundStyle(Noir.muted)

            TextField("Username", text: $account.username)
                .textFieldStyle(.roundedBorder)

            Picker("Platform", selection: $account.platform) {
                ForEach(ContentPlatform.allCases) { platform in
                    Text(platform.rawValue).tag(platform)
                }
            }

            HStack {
                Spacer()

                Button("Cancel", action: onCancel)

                Button("Save Account") {
                    account.username = cleanUsername
                    onSave(account)
                }
                .disabled(cleanUsername.isEmpty)
                .buttonStyle(.borderedProminent)
                .tint(Noir.accent)
            }
        }
        .padding(26)
        .frame(width: 440)
        .background(Noir.surface)
        .foregroundStyle(Noir.pale)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Post Editor

private struct ContentStudioPostEditor: View {
    @State private var post: ContentPost

    let onSave: (ContentPost) -> Void
    let onCancel: () -> Void
    var onDelete: ((ContentPost) -> Void)? = nil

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

    private var validTitle: Bool {
        !post.title.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Content Post")
                        .font(.system(size: 24, weight: .semibold))

                    TextField("Post title", text: $post.title)
                        .textFieldStyle(.roundedBorder)

                    Picker("Platform", selection: $post.platform) {
                        ForEach(ContentPlatform.allCases) {
                            Text($0.rawValue).tag($0)
                        }
                    }

                    Picker("Format", selection: $post.format) {
                        ForEach(ContentFormat.allCases) {
                            Text($0.rawValue).tag($0)
                        }
                    }

                    Picker("Status", selection: $post.status) {
                        ForEach(ContentStatus.allCases) {
                            Text($0.rawValue).tag($0)
                        }
                    }

                    Toggle(
                        "Set publishing date",
                        isOn: $post.hasPublishDate
                    )
                    .tint(Noir.accent)

                    if post.hasPublishDate {
                        DatePicker(
                            "Publish on",
                            selection: $post.publishDate,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                    }

                    Text("HOOK")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Noir.muted)

                    TextField("Opening line", text: $post.hook)
                        .textFieldStyle(.roundedBorder)

                    Text("CAPTION")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Noir.muted)

                    TextEditor(text: $post.caption)
                        .frame(height: 100)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .background(Noir.field)
                        .clipShape(RoundedRectangle(cornerRadius: 9))

                    Text("NOTES / SCRIPT")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Noir.muted)

                    TextEditor(text: $post.notes)
                        .frame(height: 125)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .background(Noir.field)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                }
                .padding(25)
            }

            Divider()

            HStack {
                if let onDelete {
                    Button("Delete Post", role: .destructive) {
                        onDelete(post)
                    }
                }

                Spacer()

                Button("Cancel", action: onCancel)

                Button("Save Post") {
                    post.title = post.title.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )
                    onSave(post)
                }
                .disabled(!validTitle)
                .buttonStyle(.borderedProminent)
                .tint(Noir.accent)
            }
            .padding(20)
        }
        .frame(width: 540, height: 690)
        .background(Noir.surface)
        .foregroundStyle(Noir.pale)
        .preferredColorScheme(.dark)
    }
}
