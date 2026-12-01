//
//  TaskImageExporter.swift
//  daybook.
//
//  Created by Advita Rao on 12/1/26.
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers

@MainActor
enum TaskImageExporter {

    // MARK: - Generate Task Image

    private static func generateImage(
        task: CalendarTask,
        tagName: String?
    ) -> NSImage? {

        let card = TaskShareCard(
            task: task,
            tagName: tagName
        )

        let renderer = ImageRenderer(
            content: card
                .environment(\.colorScheme, .dark)
        )

        renderer.scale = 2.0

        return renderer.nsImage
    }

    // MARK: - Export PNG

    static func export(
        task: CalendarTask,
        tagName: String?
    ) {

        guard let image = generateImage(
            task: task,
            tagName: tagName
        ),
        let tiffData = image.tiffRepresentation,
        let bitmap = NSBitmapImageRep(data: tiffData),
        let pngData = bitmap.representation(
            using: .png,
            properties: [:]
        )
        else {
            print("Failed to generate task image")
            return
        }

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = "daybook-task.png"

        guard panel.runModal() == .OK,
              let url = panel.url
        else {
            return
        }

        do {
            try pngData.write(to: url)
            print("Task image saved!")
        } catch {
            print("Failed to save image: \(error)")
        }
    }

    // MARK: - Copy Image to Clipboard

    @discardableResult
    static func copyToClipboard(
        task: CalendarTask,
        tagName: String?
    ) -> Bool {

        guard let image = generateImage(
            task: task,
            tagName: tagName
        ) else {
            print("Failed to generate clipboard image")
            return false
        }

        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()

        let success = pasteboard.writeObjects([image])

        if success {
            print("Task image copied to clipboard!")
        } else {
            print("Failed to copy task image")
        }

        return success
    }
}
