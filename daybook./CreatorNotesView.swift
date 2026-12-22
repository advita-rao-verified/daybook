//
//  CreatorNotesView.swift
//  daybook.
//
//  Created by Advita Rao on 12/21/26.
//


import SwiftUI

struct CreatorNotesView: View {

    enum NotesCategory: String, CaseIterable {
        case scripts = "Scripts"
        case ideas = "Ideas"
        case notes = "Notes"

        var icon: String {
            switch self {
            case .scripts: return "film"
            case .ideas: return "lightbulb"
            case .notes: return "note.text"
            }
        }
    }

    @State private var category: NotesCategory = .scripts
    @State private var sidebarExpanded = true

    @State private var scripts: [CreatorNote] = []
    @State private var notes: [CreatorNote] = []
    @State private var ideas: [CreatorVideoIdea] = []

    @State private var selectedScriptID: UUID?
    @State private var selectedNoteID: UUID?

    private let background = Color(hex: "#140E11")
    private let surface = Color(hex: "#21151B")
    private let accent = Color(hex: "#96334E")
    private let muted = Color(hex: "#A98B97")

    var body: some View {
        VStack(spacing: 0) {

            header

            Divider().opacity(0.15)

            categoryBar

            Divider().opacity(0.15)

            HStack(spacing: 0) {

                if sidebarExpanded && category != .ideas {
                    sidebar

                    Divider().opacity(0.15)
                }

                mainContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            Divider().opacity(0.15)

            footer
        }
        .foregroundStyle(.white)
        .background(background)
        .preferredColorScheme(.dark)
        .frame(minWidth: 360, minHeight: 380)
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 12) {

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    sidebarExpanded.toggle()
                }
            } label: {
                Image(systemName: "sidebar.left")
                    .font(.system(size: 17))
                    .foregroundStyle(muted)
            }
            .buttonStyle(.plain)
            .disabled(category == .ideas)
            .help("Toggle sidebar")

            VStack(alignment: .leading, spacing: 4) {
                Text("Creator Notes")
                    .font(.system(size: 17, weight: .semibold))

                Text("Your creative workspace")
                    .font(.system(size: 10))
                    .foregroundStyle(muted)
            }

            Spacer()

            Button {
                addItem()
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .semibold))
                    .padding(9)
                    .background(accent)
                    .clipShape(RoundedRectangle(cornerRadius: 7))
            }
            .buttonStyle(.plain)
            .help("Create new item")
        }
        .padding(16)
    }

    // MARK: - Categories

    private var categoryBar: some View {
        HStack(spacing: 6) {
            ForEach(NotesCategory.allCases, id: \.self) { item in
                Button {
                    category = item
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: item.icon)
                        Text(item.rawValue)
                    }
                    .font(.system(size: 11, weight: .medium))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(
                        category == item ? accent : Color.clear
                    )
                    .foregroundStyle(
                        category == item ? Color.white : muted
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
            }

            Spacer()
        }
        .padding(12)
    }

    // MARK: - Sidebar

    private var currentNotes: [CreatorNote] {
        category == .scripts ? scripts : notes
    }

    private var selectedID: UUID? {
        category == .scripts ? selectedScriptID : selectedNoteID
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 10) {

            Text(category == .scripts ? "MY SCRIPTS" : "MY NOTES")
                .font(.system(size: 9, weight: .semibold))
                .tracking(1.5)
                .foregroundStyle(muted)
                .padding(.horizontal, 10)
                .padding(.top, 14)

            ScrollView {
                VStack(spacing: 4) {
                    ForEach(currentNotes) { note in
                        Button {
                            selectNote(note.id)
                        } label: {
                            HStack(spacing: 6) {

                                Image(systemName:
                                    category == .scripts
                                    ? "film"
                                    : "doc.text"
                                )

                                Text(note.title.isEmpty
                                     ? "Untitled"
                                     : note.title)
                                    .lineLimit(1)

                                Spacer()
                            }
                            .font(.system(size: 11))
                            .padding(9)
                            .background(
                                selectedID == note.id
                                ? accent.opacity(0.55)
                                : Color.clear
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: 6)
                            )
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button("Delete", role: .destructive) {
                                deleteNote(note.id)
                            }
                        }
                    }
                }
                .padding(.horizontal, 6)
            }

            Button {
                addItem()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "plus")
                    Text(category == .scripts
                         ? "New script"
                         : "New note")
                }
                .font(.system(size: 11))
                .foregroundStyle(muted)
            }
            .buttonStyle(.plain)
            .padding(12)
        }
        .frame(width: 125)
        .background(surface.opacity(0.65))
    }

    // MARK: - Main Content

    @ViewBuilder
    private var mainContent: some View {

        switch category {

        case .scripts:
            if let index = scripts.firstIndex(
                where: { $0.id == selectedScriptID }
            ) {
                noteEditor(note: $scripts[index], isScript: true)
                    .id(scripts[index].id)
            } else {
                emptyState
            }

        case .notes:
            if let index = notes.firstIndex(
                where: { $0.id == selectedNoteID }
            ) {
                noteEditor(note: $notes[index], isScript: false)
                    .id(notes[index].id)
            } else {
                emptyState
            }

        case .ideas:
            ideasView
        }
    }

    // MARK: - Note Editor

    private func noteEditor(
        note: Binding<CreatorNote>,
        isScript: Bool
    ) -> some View {

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {

                TextField("Untitled", text: note.title)
                    .font(.system(size: 23, weight: .semibold))
                    .textFieldStyle(.plain)

                if isScript {
                    editorSection(
                        title: "HOOK",
                        placeholder: "Grab their attention...",
                        text: note.hook,
                        height: 85
                    )
                }

                editorSection(
                    title: isScript ? "SCRIPT" : "NOTE",
                    placeholder: "Start writing...",
                    text: note.body,
                    height: 240
                )
            }
            .padding(18)
        }
    }

    private func editorSection(
        title: String,
        placeholder: String,
        text: Binding<String>,
        height: CGFloat
    ) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.system(size: 9, weight: .semibold))
                .tracking(2)
                .foregroundStyle(muted)

            ZStack(alignment: .topLeading) {

                TextEditor(text: text)
                    .font(.system(size: 12))
                    .scrollContentBackground(.hidden)
                    .padding(7)

                if text.wrappedValue.isEmpty {
                    Text(placeholder)
                        .font(.system(size: 12))
                        .foregroundStyle(muted.opacity(0.6))
                        .padding(12)
                        .allowsHitTesting(false)
                }
            }
            .frame(minHeight: height)
            .background(surface)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    // MARK: - Video Ideas

    private var ideasView: some View {

        ScrollView {
            VStack(alignment: .leading, spacing: 14) {

                Text("Video Ideas")
                    .font(.system(size: 23, weight: .semibold))

                Text("\(ideas.filter { $0.isCompleted }.count) of \(ideas.count) completed")
                    .font(.system(size: 11))
                    .foregroundStyle(muted)

                ForEach($ideas) { $idea in

                    VStack(alignment: .leading, spacing: 10) {

                        HStack(spacing: 9) {

                            Button {
                                idea.isCompleted.toggle()
                            } label: {
                                Image(systemName: idea.isCompleted
                                      ? "checkmark.square.fill"
                                      : "square")
                                    .font(.system(size: 17))
                                    .foregroundStyle(
                                        idea.isCompleted ? accent : muted
                                    )
                            }
                            .buttonStyle(.plain)

                            TextField("Idea name", text: $idea.title)
                                .font(.system(size: 13, weight: .medium))
                                .textFieldStyle(.plain)
                                .strikethrough(idea.isCompleted)

                            Button {
                                let id = idea.id
                                ideas.removeAll { $0.id == id }
                            } label: {
                                Image(systemName: "trash")
                                    .font(.system(size: 10))
                                    .foregroundStyle(muted)
                            }
                            .buttonStyle(.plain)
                        }

                        ZStack(alignment: .topLeading) {

                            TextEditor(text: $idea.details)
                                .font(.system(size: 12))
                                .scrollContentBackground(.hidden)
                                .padding(5)

                            if idea.details.isEmpty {
                                Text("Add details about this idea...")
                                    .font(.system(size: 11))
                                    .foregroundStyle(muted.opacity(0.6))
                                    .padding(10)
                                    .allowsHitTesting(false)
                            }
                        }
                        .frame(minHeight: 65)
                        .background(background)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 6)
                        )
                        .padding(.leading, 26)
                    }
                    .padding(12)
                    .background(surface)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 9)
                    )
                }

                Button {
                    ideas.append(CreatorVideoIdea())
                } label: {
                    HStack {
                        Image(systemName: "plus")
                        Text("Add video idea")
                        Spacer()
                    }
                    .font(.system(size: 12))
                    .foregroundStyle(muted)
                    .padding(12)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(
                                muted.opacity(0.3),
                                style: StrokeStyle(
                                    lineWidth: 1,
                                    dash: [5]
                                )
                            )
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(18)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {

            Image(systemName: category.icon)
                .font(.system(size: 28))
                .foregroundStyle(accent)

            Text(category == .scripts
                 ? "Your next video starts here."
                 : "Make room for your thoughts.")
                .font(.system(size: 13, weight: .medium))
                .multilineTextAlignment(.center)

            Button {
                addItem()
            } label: {
                Text(category == .scripts
                     ? "+ New script"
                     : "+ New note")
                    .font(.system(size: 12))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(accent)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 7)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {

            Circle()
                .fill(accent)
                .frame(width: 5, height: 5)

            Text("Creative workspace")
                .font(.system(size: 10))
                .foregroundStyle(muted)

            Spacer()

            Text("daybook.")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(muted)
        }
        .padding(12)
    }

    // MARK: - Actions

    private func addItem() {
        switch category {

        case .scripts:
            let script = CreatorNote()
            scripts.append(script)
            selectedScriptID = script.id

        case .notes:
            let note = CreatorNote()
            notes.append(note)
            selectedNoteID = note.id

        case .ideas:
            ideas.append(CreatorVideoIdea())
        }
    }

    private func selectNote(_ id: UUID) {
        if category == .scripts {
            selectedScriptID = id
        } else {
            selectedNoteID = id
        }
    }

    private func deleteNote(_ id: UUID) {
        if category == .scripts {
            scripts.removeAll { $0.id == id }

            if selectedScriptID == id {
                selectedScriptID = scripts.first?.id
            }
        } else {
            notes.removeAll { $0.id == id }

            if selectedNoteID == id {
                selectedNoteID = notes.first?.id
            }
        }
    }
}

#Preview {
    CreatorNotesView()
        .frame(width: 550, height: 650)
}
