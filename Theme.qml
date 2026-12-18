pragma Singleton

import QtQuick
import QtCore

QtObject {
    id: theme
    /*
        primary: 追加ボタン等、メインカラー
        secondary: テーブルヘッダ等、サブカラー
        accent: 期限が迫った時の警告色
        background: 背景色
        surface: タスクやダイアログの面に使う色
        text: 文字色、主にsurfaceの上に置かれる
    */
    readonly property var palettes: ({
        defo: {
            primary: "#4B8B62",
            secondary: "#D6E0D8",
            accent: "#F59E0B",
            background: "#E3F1E6",
            surface: "#F0F7E2",
            text: "#0F172A"
        },
        omori: {
            primary: "#A168F9",
            secondary: "#C8A4E9",
            accent: "#9EC5E2",
            background: "#F6C0F8",
            surface: "#FEFBFF",
            text: "#000000"
        },
        kel: {
            primary: "#FFAB00",
            secondary: "#814600",
            accent: "#26009D",
            background: "#FFC836",
            surface: "#E0E2FF",
            text: "#000000"
        },
        snivy: {
            primary: "#B10A0A",
            secondary: "#FFC700",
            accent: "#00C522",
            background: "#0B9212",
            surface: "#F5EE94",
            text: "#000000"
        },
        spring: {
            primary: "#FF9B9B",
            secondary: "#58C0E7",
            accent: "#22BA5A",
            background: "#A9FF8F",
            surface: "#F8FF90",
            text: "#000000"
        },
        summer: {
            primary: "#FF8D00",
            secondary: "#007EA7",
            accent: "#FFFFFF",
            background: "#00A8E8",
            surface: "#FFD166",
            text: "#153243"
        },
        autumn: {
            primary: "#4F3711",
            secondary: "#986B27",
            accent: "#7FB4FB",
            background: "#EBB930",
            surface: "#FBDE96",
            text: "#000000"
        },
        winter: {
            primary: "#230745",
            secondary: "#FFFFFF",
            accent: "#B3E3F4",
            background: "#E3E3FF",
            surface: "#D6FFFB",
            text: "#020B36"
        },
        night: {
            primary: "#C3924F",
            secondary: "#E2E2E2",
            accent: "#E59A27",
            background: "#03214A",
            surface: "#D1A77F",
            text: "#000000"
        },
        lobotomy: {
            primary: "#FC3A3A",
            secondary: "#A562AF",
            accent: "#00AEDB",
            background: "#D7C18E",
            surface: "#E9E9E9",
            text: "#161616"
        },
        wandahoi: {
            primary: "#BB88EE",
            secondary: "#FF66BB",
            accent: "#33DD99",
            background: "#FFBB00",
            surface: "#EEFFFF",
            text: "#000000"
        }
    })
    readonly property var themeOrder: ["defo", "omori", "kel", "snivy", "spring", "summer", "autumn", "winter", "night", "lobotomy", "wandahoi"]

    property var settings: Settings {
        category: "Appearance"
        property string themeName: "defo"
        property bool petEnabled: true
    }

    readonly property string currentName: palettes[settings.themeName] ? settings.themeName : "defo"
    readonly property var colors: palettes[currentName]
    readonly property string onPrimary: readableText(colors.primary)
    readonly property string onSecondary: readableText(colors.secondary)
    readonly property string onAccent: readableText(colors.accent)
    readonly property string onBackground: readableText(colors.background)
    readonly property string white: "#FFFFFF"

    function nextTheme() {
        var currentIndex = themeOrder.indexOf(currentName)
        settings.themeName = themeOrder[(currentIndex + 1) % themeOrder.length]
    }

    function readableText(color) {
        function linearChannel(hex, offset) {
            var value = parseInt(hex.slice(offset, offset + 2), 16) / 255
            return value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4)
        }

        var luminance = 0.2126 * linearChannel(color, 1)
                + 0.7152 * linearChannel(color, 3)
                + 0.0722 * linearChannel(color, 5)
        var lightContrast = 1.05 / (luminance + 0.05)
        var darkContrast = (luminance + 0.05) / 0.05
        return lightContrast >= darkContrast ? "#FFFFFF" : "#111111"
    }
}
