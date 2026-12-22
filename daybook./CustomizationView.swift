//
//  CustomizationView.swift
//  daybook.
//
//  Created by Advita Rao on 12/21/26.
//


import SwiftUI

struct CustomizationView: View {

    @ObservedObject private var themeStore =
        DaybookThemeStore.shared

    private var theme: DaybookTheme {
        themeStore.currentTheme
    }

    private let columns = [
        GridItem(.adaptive(minimum: 165), spacing: 16)
    ]

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 30) {

                header

                Divider()

                appearanceSection

                Divider()

                currentThemeSection

            }
            .padding(32)
            .frame(maxWidth: 1100)
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: theme.background))
        .foregroundStyle(Color(hex: theme.pale))
        .preferredColorScheme(
            theme.isDark ? .dark : .light
        )
    }

    private var header: some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("YOUR WORKSPACE")
                .font(.system(size: 10, weight: .semibold))
                .tracking(3)
                .foregroundStyle(Color(hex: theme.accent))

            Text("Customization")
                .font(.system(size: 32, weight: .semibold))

            Text("Make Daybook feel like yours.")
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: theme.muted))
        }
    }

    private var appearanceSection: some View {

        VStack(alignment: .leading, spacing: 18) {

            Text("Appearance")
                .font(.system(size: 19, weight: .semibold))

            Text("Choose a color theme for your workspace.")
                .font(.system(size: 12))
                .foregroundStyle(Color(hex: theme.muted))

            LazyVGrid(columns: columns, spacing: 20) {

                ForEach(DaybookTheme.presets) { preset in

                    themeCard(preset)
                }
            }
        }
    }

    private func themeCard(
        _ preset: DaybookTheme
    ) -> some View {

        let selected = theme.id == preset.id

        return Button {

            withAnimation(.easeInOut(duration: 0.2)) {
                themeStore.selectTheme(preset)
            }

        } label: {

            VStack(alignment: .leading, spacing: 10) {

                HStack(spacing: 5) {

                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color(hex: preset.surface))
                        .frame(width: 35)

                    VStack(alignment: .leading, spacing: 6) {

                        RoundedRectangle(cornerRadius: 3)
                            .fill(
                                Color(hex: preset.pale)
                                    .opacity(0.4)
                            )
                            .frame(width: 55, height: 6)

                        ForEach(0..<3) { index in

                            RoundedRectangle(cornerRadius: 3)
                                .fill(
                                    Color(hex:
                                        index == 1
                                        ? preset.accent
                                        : preset.field
                                    )
                                )
                                .frame(height: 15)
                        }
                    }
                }
                .padding(12)
                .frame(height: 100)
                .background(Color(hex: preset.background))
                .clipShape(RoundedRectangle(cornerRadius: 9))
                .overlay {

                    RoundedRectangle(cornerRadius: 9)
                        .strokeBorder(
                            selected
                            ? Color(hex: theme.accent)
                            : Color(hex: theme.grid),
                            lineWidth: selected ? 2 : 1
                        )
                }

                HStack {

                    Text(preset.name)
                        .font(.system(size: 12, weight: .medium))

                    Spacer()

                    if selected {

                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(
                                Color(hex: theme.accent)
                            )
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var currentThemeSection: some View {

        VStack(alignment: .leading, spacing: 14) {

            Text("Current theme")
                .font(.system(size: 19, weight: .semibold))

            HStack {

                VStack(alignment: .leading, spacing: 5) {

                    Text(theme.name)
                        .font(.system(size: 15, weight: .medium))

                    Text("Your active appearance")
                        .font(.system(size: 11))
                        .foregroundStyle(
                            Color(hex: theme.muted)
                        )
                }

                Spacer()

                ForEach(
                    [
                        theme.background,
                        theme.surface,
                        theme.field,
                        theme.accent,
                        theme.pale
                    ].indices,
                    id: \.self
                ) { index in

                    let colors = [
                        theme.background,
                        theme.surface,
                        theme.field,
                        theme.accent,
                        theme.pale
                    ]

                    Circle()
                        .fill(Color(hex: colors[index]))
                        .frame(width: 25, height: 25)
                        .overlay {

                            Circle()
                                .strokeBorder(
                                    Color(hex: theme.grid),
                                    lineWidth: 1
                                )
                        }
                }
            }
            .padding(18)
            .background(Color(hex: theme.surface))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

#Preview {
    CustomizationView()
        .frame(width: 900, height: 700)
}
