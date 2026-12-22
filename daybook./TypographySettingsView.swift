//
//  TypographySettingsView.swift
//  daybook.
//
//  Created by Advita Rao on 12/22/26.
//


import SwiftUI

struct TypographySettingsView: View {

    @ObservedObject private var typographyStore =
        DaybookTypographyStore.shared

    @ObservedObject private var themeStore =
        DaybookThemeStore.shared

    private var typography: DaybookTypography {
        typographyStore.settings
    }

    private var theme: DaybookTheme {
        themeStore.currentTheme
    }

    private var accent: Color {
        Color(hex: theme.accent)
    }

    private var muted: Color {
        Color(hex: theme.muted)
    }

    private var surface: Color {
        Color(hex: theme.surface)
    }

    var body: some View {

        VStack(alignment: .leading, spacing: 22) {

            header

            fontSelection

            livePreview

            Divider()

            typographyControls

            resetButton
        }
        .foregroundStyle(Color(hex: theme.pale))
        .tint(accent)
    }

    // MARK: - Header

    private var header: some View {

        VStack(alignment: .leading, spacing: 7) {

            Text("Typography")
                .font(.system(size: 19, weight: .semibold))

            Text("Give your workspace its own personality.")
                .font(.system(size: 12))
                .foregroundStyle(muted)
        }
    }

    // MARK: - Font Selection

    private var fontSelection: some View {

        LazyVGrid(
            columns: [
                GridItem(.adaptive(minimum: 150), spacing: 14)
            ],
            spacing: 14
        ) {

            ForEach(DaybookFontStyle.allCases) { style in

                fontCard(style)
            }
        }
    }

    private func fontCard(
        _ style: DaybookFontStyle
    ) -> some View {

        let selected = typography.fontStyle == style

        return Button {

            withAnimation(.easeInOut(duration: 0.2)) {
                typographyStore.selectFont(style)
            }

        } label: {

            VStack(alignment: .leading, spacing: 12) {

                HStack {

                    Text("Aa")
                        .font(.system(
                            size: 38,
                            weight: .medium,
                            design: style.design
                        ))

                    Spacer()

                    if selected {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(accent)
                    }
                }

                Text(style.rawValue)
                    .font(.system(size: 13, weight: .semibold))

                Text(style.description)
                    .font(.system(size: 10))
                    .foregroundStyle(muted)
                    .lineLimit(2)
            }
            .padding(16)
            .frame(
                maxWidth: .infinity,
                minHeight: 125,
                alignment: .leading
            )
            .background(surface)
            .clipShape(
                RoundedRectangle(cornerRadius: 12)
            )
            .overlay {

                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        selected
                        ? accent
                        : Color(hex: theme.grid),
                        lineWidth: selected ? 2 : 1
                    )
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Live Preview

    private var livePreview: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text("LIVE PREVIEW")
                .font(.system(size: 10, weight: .semibold))
                .tracking(2)
                .foregroundStyle(muted)

            Text("Make today count.")
                .font(typography.heading(size: 28))
                .tracking(CGFloat(typography.letterSpacing))

            Text("A little progress every day adds up.")
                .font(typography.bodyFont)
                .tracking(CGFloat(typography.letterSpacing))
                .foregroundStyle(muted)

            ForEach(
                ["Morning planning", "Creative work", "Daily reflection"],
                id: \.self
            ) { task in

                HStack(spacing: 12) {

                    RoundedRectangle(cornerRadius: 2)
                        .fill(accent)
                        .frame(width: 3, height: 25)

                    Text(task)
                        .font(typography.bodyFont)
                        .tracking(
                            CGFloat(typography.letterSpacing)
                        )

                    Spacer()

                    Image(systemName: "circle")
                        .foregroundStyle(muted)
                }
                .padding(12)
                .background(Color(hex: theme.field))
                .clipShape(
                    RoundedRectangle(cornerRadius: 8)
                )
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Typography Controls

    private var typographyControls: some View {

        VStack(alignment: .leading, spacing: 24) {

            VStack(alignment: .leading, spacing: 10) {

                HStack {

                    Text("Text size")
                        .font(.system(size: 13, weight: .medium))

                    Spacer()

                    Text("\(Int(typography.textSize)) pt")
                        .font(.system(size: 12))
                        .monospacedDigit()
                        .foregroundStyle(muted)
                }

                Slider(
                    value: Binding(
                        get: { typography.textSize },
                        set: { typographyStore.updateTextSize($0) }
                    ),
                    in: 11...18,
                    step: 1
                )

                HStack {
                    Text("Smaller")
                    Spacer()
                    Text("Larger")
                }
                .font(.system(size: 10))
                .foregroundStyle(muted)
            }

            Divider()

            VStack(alignment: .leading, spacing: 12) {

                Text("Heading weight")
                    .font(.system(size: 13, weight: .medium))

                Picker(
                    "Heading weight",
                    selection: Binding(
                        get: { typography.headingWeight },
                        set: {
                            typographyStore.updateHeadingWeight($0)
                        }
                    )
                ) {

                    ForEach(
                        DaybookHeadingWeight.allCases
                    ) { weight in

                        Text(weight.rawValue)
                            .tag(weight)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            Divider()

            VStack(alignment: .leading, spacing: 10) {

                HStack {

                    Text("Letter spacing")
                        .font(.system(size: 13, weight: .medium))

                    Spacer()

                    Text(
                        String(
                            format: "%.1f pt",
                            typography.letterSpacing
                        )
                    )
                    .font(.system(size: 12))
                    .monospacedDigit()
                    .foregroundStyle(muted)
                }

                Slider(
                    value: Binding(
                        get: { typography.letterSpacing },
                        set: {
                            typographyStore.updateLetterSpacing($0)
                        }
                    ),
                    in: 0...2,
                    step: 0.1
                )

                HStack {
                    Text("Compact")
                    Spacer()
                    Text("Wide")
                }
                .font(.system(size: 10))
                .foregroundStyle(muted)
            }
        }
        .padding(20)
        .background(surface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Reset

    private var resetButton: some View {

        Button {

            withAnimation(.easeInOut(duration: 0.2)) {
                typographyStore.reset()
            }

        } label: {

            HStack(spacing: 7) {

                Image(systemName: "arrow.counterclockwise")

                Text("Reset typography")
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(muted)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(surface)
            .clipShape(
                RoundedRectangle(cornerRadius: 8)
            )
        }
        .buttonStyle(.plain)
    }
}
