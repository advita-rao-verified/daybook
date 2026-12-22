//
//  CreatorNotesWindow.swift
//  daybook.
//
//  Created by Advita Rao on 12/21/26.
//


import SwiftUI
import AppKit

final class CreatorNotesWindow {

    static let shared = CreatorNotesWindow()

    private var panel: NSPanel?

    private init() {}

    func show() {

        if let panel = panel {
            panel.makeKeyAndOrderFront(nil)
            return
        }

        let newPanel = NSPanel(
            contentRect: NSRect(
                x: 0,
                y: 0,
                width: 500,
                height: 650
            ),
            styleMask: [
                .titled,
                .closable,
                .miniaturizable,
                .resizable
            ],
            backing: .buffered,
            defer: false
        )

        newPanel.title = "Creator Notes"
        newPanel.titlebarAppearsTransparent = true
        newPanel.isFloatingPanel = true
        newPanel.level = .floating
        newPanel.isMovableByWindowBackground = true
        newPanel.isReleasedWhenClosed = false
        newPanel.hidesOnDeactivate = false

        newPanel.minSize = NSSize(
            width: 360,
            height: 380
        )

        newPanel.contentView = NSHostingView(
            rootView: CreatorNotesView()
        )

        newPanel.center()

        panel = newPanel

        newPanel.makeKeyAndOrderFront(nil)
    }

    func hide() {
        panel?.orderOut(nil)
    }
}
