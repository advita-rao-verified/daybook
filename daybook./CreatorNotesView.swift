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

    @State private var selectedCategory: NotesCategory = .scripts
    @State private var noteTitle = ""
    @State private var hook = ""
    @State private var script = ""
    @State private var idea = ""
    @State private var notes = ""

    private let background = Color(hex: "#140E11")
    private let surface = Color(hex: "#21151B")
    private let accent = Color(hex: "#96334E")
    private let muted = Color(hex: "#A98B97")

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {

            header

            Divider().opacity(0.15)

            categoryBar

            Divider().opacity(0.15)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    TextField("Untitled", text: $noteTitle)
                        .font(.system(size: 26, weight: .semibold))
                        .textFieldStyle(.plain)

                    switch selectedCategory {

                    case .scripts:
                        editorSection(
                            title: "HOOK",
                            placeholder: "How will you grab their attention?",
                            text: $hook,
                            height: 90
                        )

                        editorSection(
                            title: "SCRIPT",
                            placeholder: "Start writing your video script...",
                            text: $script,
                            height: 230
                        )

                    case .ideas:
                        editorSection(
                            title: "CONTENT IDEA",
                            placeholder: "What's your next big idea?",
                            text: $idea,
                            height: 260
                        )

                    case .notes:
                        editorSection(
                            title: "NOTES",
                            placeholder: "Write anything here...",
                            text: $notes,
                            height: 260
                        )
                    }
                }
                .padding(22)
            }

            Divider().opacity(0.15)

            footer
        }
        .foregroundStyle(.white)
        .background(background)
        .preferredColorScheme(.dark)
        .frame(minWidth: 360, minHeight: 380)
    }

    private var header: some View {
        HStack(spacing: 12) {

            Image(systemName: "square.and.pencil")
                .font(.system(size: 20))
                .foregroundStyle(accent)

            VStack(alignment: .leading, spacing: 3) {
                Text("Creator Notes")
                    .font(.system(size: 18, weight: .semibold))

                Text("A space for your next big idea.")
                    .font(.system(size: 11))
                    .foregroundStyle(muted)
            }

            Spacer()
        }
        .padding(20)
    }

    private var categoryBar: some View {
        HStack(spacing: 8) {
            ForEach(NotesCategory.allCases, id: \.self) { category in

                Button {
                    selectedCategory = category
                } label: {
                    HStack(spacing: 6) {

                        Image(systemName: category.icon)

                        Text(category.rawValue)
                    }
                    .font(.system(size: 12, weight: .medium))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(
                        selectedCategory == category
                        ? accent
                        : Color.clear
                    )
                    .foregroundStyle(
                        selectedCategory == category
                        ? Color.white
                        : muted
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 7))
                }
                .buttonStyle(.plain)
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func editorSection(
        title: String,
        placeholder: String,
        text: Binding<String>,
        height: CGFloat
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            Text(title)
                .font(.system(size: 10, weight: .semibold))
                .tracking(2)
                .foregroundStyle(muted)

            ZStack(alignment: .topLeading) {

                if text.wrappedValue.isEmpty {
                    Text(placeholder)
                        .font(.system(size: 13))
                        .foregroundStyle(muted.opacity(0.65))
                        .padding(12)
                        .allowsHitTesting(false)
                }

                TextEditor(text: text)
                    .font(.system(size: 13))
                    .scrollContentBackground(.hidden)
                    .padding(7)
            }
            .frame(minHeight: height)
            .background(surface)
            .clipShape(RoundedRectangle(cornerRadius: 9))
            .overlay {
                RoundedRectangle(cornerRadius: 9)
                    .strokeBorder(
                        Color.white.opacity(0.06),
                        lineWidth: 1
                    )
            }
        }
    }

    private var footer: some View {
        HStack {

            Circle()
                .fill(accent)
                .frame(width: 6, height: 6)

            Text("Creative workspace")
                .font(.system(size: 11))
                .foregroundStyle(muted)

            Spacer()

            Text("daybook.")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(muted)
        }
        .padding(16)
    }
}

#Preview {
    CreatorNotesView()
        .frame(width: 500, height: 650)
}
