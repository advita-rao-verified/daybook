//
//  UnscheduledFloatingPalen.swift
//  daybook.
//
//  Created by Advita Rao on 11/30/26.
//


import SwiftUI

struct UnscheduledFloatingPanel<Content: View>: View {

    @Binding var isPresented: Bool

    @ViewBuilder let content: Content

    @State private var position = CGSize.zero
    @State private var dragStart = CGSize.zero

    var body: some View {
        VStack(spacing: 0) {

            // draggable title bar
            HStack(spacing: 10) {
                Image(systemName: "square.stack.3d.up")
                    .foregroundStyle(Color(hex: "#D88A9C"))

                Text("unscheduled")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(hex: "#FFF1F3"))

                Spacer()

                Text("noir.")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color(hex: "#A98A93"))

                Button {
                    isPresented = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color(hex: "#C7A9B2"))
                        .frame(width: 26, height: 26)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(Color(hex: "#34212B"))
            .contentShape(Rectangle())
            .gesture(
                DragGesture()
                    .onChanged { value in
                        position = CGSize(
                            width: dragStart.width
                                + value.translation.width,
                            height: dragStart.height
                                + value.translation.height
                        )
                    }
                    .onEnded { _ in
                        dragStart = position
                    }
            )

            Divider()
                .overlay(Color(hex: "#583741"))

            // actual task list goes here
            content
                .frame(maxWidth: .infinity)
        }
        .frame(width: 370)
        .background(Color(hex: "#25151B"))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    Color(hex: "#69404D"),
                    lineWidth: 1
                )
        }
        .shadow(
            color: .black.opacity(0.4),
            radius: 28,
            x: 0,
            y: 14
        )
        .offset(position)
    }
}
