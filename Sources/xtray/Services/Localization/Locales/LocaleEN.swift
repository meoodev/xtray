import Foundation

enum LocaleEN {
    static let strings: [L10nKey: String] = [
        // Tabs
        .tabClipboard: "Clipboard",
        .tabFiles: "Files",
        .tabConverter: "Converter",
        .tabFocus: "Focus",
        .tabBunny: "Bunny",
        .tabText: "Text",

        // Settings sections
        .settingsGeneral: "General",
        .settingsAnimation: "Animation",
        .settingsAppearance: "Appearance",
        .settingsBehavior: "Behavior",
        .settingsClipboard: "Clipboard",
        .settingsFiles: "Files",
        .settingsBunny: "Bunny",

        // Sidebar / Common
        .openIsland: "Open Island",
        .reset: "Reset",
        .clear: "Clear",
        .delete: "Delete",
        .importAction: "Import…",
        .exportAction: "Export…",
        .language: "Language",
        .settingsTooltip: "Settings",

        // Units & relative time
        .timeNow: "now",
        .unitSecondShort: "s",
        .unitMinuteShort: "m",
        .unitHourShort: "h",
        .unitDayShort: "d",

        // Status bar menu
        .menuToggleIsland: "Show / Hide Island",
        .menuSettings: "Settings…",
        .menuClearHistory: "Clear History",
        .menuQuit: "Quit",

        // General
        .sectionConfig: "Bunny Configuration",
        .configFileLabel: "JSON settings file",
        .configSaved: "Config saved",
        .configImported: "Config imported",
        .configInvalidFile: "Invalid file",
        .configSaveError: "Save error",
        .configResetDone: "Settings reset",
        .sectionManagement: "Management",
        .resetAllSettings: "Reset all settings",
        .sectionAbout: "About",

        // Clipboard
        .searchPlaceholder: "Search…",
        .historyEmpty: "History is empty",
        .pin: "Pin",
        .unpin: "Unpin",
        .clearHistory: "Clear history",
        .clipboardImage: "Image",
        .clipboardColor: "Color",

        // Files
        .dropFilesHere: "Drop files here",
        .releaseFiles: "Release to add",
        .addFiles: "Add files",
        .clearShelf: "Clear shelf",
        .revealInFinder: "Reveal in Finder",
        .fileMissing: "File moved or deleted",
        .shelfFolder: "Folder",
        .shelfFile: "File",

        // Focus & Calendar
        .events: "Events",
        .connectCalendar: "Connect Calendar",
        .noUpcomingEvents: "No upcoming events",
        .done: "Done",
        .calendarAllDay: "all day",
        .calendarToday: "today",
        .calendarTomorrow: "tomorrow",
        .calendarEventFallback: "Event",

        // Bunny
        .connectAPI: "Connect API",
        .askAnything: "Ask anything…",
        .askPlaceholder: "Ask Bunny…",
        .thinking: "Thinking…",
        .commandLabel: "Command · zsh",
        .runCommand: "Run",
        .declineCommand: "Decline",
        .declined: "Cancelled",
        .copy: "Copy",
        .terminalActive: "Terminal active",
        .exitCodePrefix: "Exit",
        .bunnyPromptDownloads: "What's in ~/Downloads?",
        .bunnyPromptDiskSpace: "Free disk space",
        .bunnyPromptDesktop: "Organize ~/Desktop",
        .bunnyErrorInvalidURL: "Invalid API URL in Bunny settings.",
        .bunnyErrorRequestBuild: "Failed to build request.",
        .bunnyErrorHTTPPrefix: "HTTP Error",
        .bunnyErrorEmptyResponse: "Empty response from API.",
        .bunnyEmptyOutput: "(empty output)",

        // Converter
        .converterValuePlaceholder: "Value",
        .converterCurrency: "Currency",
        .converterLength: "Length",
        .converterWeight: "Weight",
        .converterTemperature: "Temp",
        .converterData: "Data",
        .converterCSS: "CSS",

        // Animation presets
        .presetSmooth: "Smooth",
        .presetSnappy: "Snappy",
        .presetBouncy: "Bouncy",
        .presetCustomFem: "Custom",

        // Surface presets
        .surfaceSoftNotch: "Soft Black",
        .surfaceGraphite: "Graphite",
        .surfacePureBlack: "Pure Black",
        .surfaceLight: "Light",

        // Accent presets
        .accentNeutral: "Neutral",
        .accentBlue: "Blue",
        .accentMint: "Mint",
        .accentAmber: "Amber",
        .accentLavender: "Lavender",
        .presetCustomMasc: "Custom",

        // Contour modes / line styles
        .glowAccent: "Accent",
        .glowGradient: "Gradient",
        .contourBoth: "Always",
        .contourExpanded: "Expanded",
        .contourCollapsed: "Collapsed",
        .lineSolid: "Solid",
        .lineDashed: "Dashed",

        // Settings — Animation
        .sectionSpring: "Spring",
        .speed: "Speed",
        .damping: "Damping",
        .contentAnimation: "Content animation",
        .sectionShapeAndSize: "Shape & Size",
        .width: "Width",
        .height: "Height",
        .cornerRadius: "Corner radius",

        // Settings — Appearance
        .sectionBackground: "Background",
        .theme: "Theme",
        .brightness: "Brightness",
        .textContrast: "Text contrast",
        .sectionIslandColors: "Island Colors",
        .colorTop: "Top background",
        .colorBottom: "Bottom background",
        .colorCards: "Cards",
        .colorPrimaryText: "Primary text",
        .colorSecondaryText: "Secondary text",
        .colorBorder: "Border",
        .sectionAccent: "Accent",
        .colorLabel: "Color",
        .palette: "Palette",
        .sectionContour: "Contour Outline",
        .contour: "Contour",
        .contourColor: "Contour color",
        .secondColor: "Second color",
        .lineStyle: "Line style",
        .topFade: "Top fade",
        .thicknessExpanded: "Thickness (expanded)",
        .brightnessExpanded: "Brightness (expanded)",
        .colorMatchesExpanded: "Match expanded color",
        .colorCollapsed: "Color (collapsed)",
        .thicknessCollapsed: "Thickness (collapsed)",
        .brightnessCollapsed: "Brightness (collapsed)",
        .notchOffset: "Notch offset",
        .ambientTint: "Ambient tint",
        .tintStrength: "Tint strength",
        .sectionShadow: "Shadow",
        .softShadow: "Soft shadow",
        .intensity: "Intensity",
        .previewSample: "Sample item",

        // Settings — Behavior
        .sectionHoverAndHide: "Hover & Hide",
        .hideWhenCollapsed: "Hide when collapsed",
        .extendedHoverZone: "Extended hover zone",
        .openOnHover: "Open on hover",
        .openDelay: "Open delay",
        .closeDelay: "Close delay",
        .sectionNavigation: "Navigation",
        .swipeSensitivity: "Swipe sensitivity",
        .sectionAfterCopy: "After Copy",
        .autoCollapse: "Collapse automatically",
        .delay: "Delay",

        // Settings — Clipboard
        .sectionHistory: "History",
        .maxItems: "Max items",
        .pollInterval: "Poll interval",
        .ignorePasswords: "Ignore passwords",
        .sectionStorage: "Storage",
        .savedItemsPrefix: "Saved items:",

        // Settings — Files
        .sectionDragAndDrop: "Drag & Drop",
        .alwaysCopy: "Always copy",
        .removeAfterDrag: "Remove after drag",
        .shelfFilesPrefix: "Files on shelf:",

        // Settings — Bunny
        .sectionAPIConnection: "API Connection",
        .modelLabel: "Model",
        .sectionPrompt: "Prompt",
        .systemPromptPlaceholder: "System instruction…",
        .sectionWorkMode: "Mode",
        .thinkingMode: "Thinking mode",
        .terminalAccess: "Terminal access",
        .autoRunCommands: "Run without confirmation",

        // Updates
        .sectionUpdates: "Updates",
        .autoCheckUpdates: "Check for updates automatically",
        .checkForUpdates: "Check for updates",
        .checkingUpdates: "Checking…",
        .upToDate: "You're up to date",
        .updateAvailablePrefix: "Update available",
        .installUpdate: "Update",
        .downloadingUpdate: "Downloading…",
        .installingUpdate: "Installing…",
        .updateNotificationTitle: "xtray Update",
        .updateMenuItemPrefix: "Update to",
        .updateErrorPrefix: "Error:",

        // Text (dictation & translation)
        .textDictate: "Dictate",
        .textStop: "Stop",
        .textTranscribing: "Transcribing…",
        .textTranslate: "Translate",
        .textTranslating: "Translating…",
        .textInputPlaceholder: "Dictate or type text to translate…",
        .textOutputPlaceholder: "Translation will appear here",
        .textCopied: "Copied",
        .textSwapLanguages: "Swap languages",
        .textModelsHint: "Local models: tinyasr & tinytranslate",
        .textInstallModel: "Install",
        .textModelNotInstalled: "Model not installed",
        .textShowOriginal: "Show original"
    ]
}
