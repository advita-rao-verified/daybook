//
//  TaskSHareSheet.swift
//  daybook.
//
//  Created by Advita Rao on 12/2/26.
//

import SwiftUI

struct TaskShareSheet: View {
    let task: CalendarTask
    let tagName: String?

    let onClose: () -> Void

    @State private var imageCopied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {

            // MARK: - Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("DAYBOOK / SHARE")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(2)
                        .foregroundStyle(.secondary)

                    Text("share your task")
                        .font(.system(size: 24, weight: .semibold))
                }

                Spacer()

                Button(action: onClose) {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.plain)
            }

            // MARK: - Task Preview
            TaskShareCard(
                task: task,
                tagName: tagName
            )
            .scaleEffect(0.48, anchor: .topLeading)
            .frame(width: 326, height: 210, alignment: .topLeading)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Text("how would you like to share?")
                .font(.system(size: 14, weight: .medium))

            // MARK: - Sharing Options
            HStack(spacing: 12) {

                shareButton(
                    title: "gmail",
                    icon: "envelope"
                ) {
                    let copied = TaskImageExporter.copyToClipboard(
                        task: task,
                        tagName: tagName
                    )

                    imageCopied = copied

                    GmailShare.share(
                        task: task,
                        tagName: tagName
                    )
                }

                shareButton(
                    title: imageCopied ? "copied!" : "copy image",
                    icon: imageCopied ? "checkmark" : "doc.on.doc"
                ) {
                    imageCopied = TaskImageExporter.copyToClipboard(
                        task: task,
                        tagName: tagName
                    )
                }
            }

            // MARK: - Instructions
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "info.circle")
                    .foregroundStyle(.secondary)

                Text(
                    "when sharing with gmail, click inside your email " +
                    "and press ⌘V to paste your task card."
                )
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .padding(24)
        .frame(width: 400)
        .background(Color(red: 0.13, green: 0.08, blue: 0.10))
        .foregroundStyle(.white)
    }

    private func shareButton(
        title: String,
        icon: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20))

                Text(title)
                    .font(.system(size: 12, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 70)
            .background(.white.opacity(0.07))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

