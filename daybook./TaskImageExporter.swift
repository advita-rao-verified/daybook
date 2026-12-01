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

    static func export(
        task: CalendarTask,
        tagName: String?
    ) {
        let card = TaskShareCard(
            task: task,
            tagName: tagName
        )

        let renderer = ImageRenderer(
            content: card
                .environment(\.colorScheme, .dark)
        )

        renderer.scale = 2.0

        guard let image = renderer.nsImage,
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
}
