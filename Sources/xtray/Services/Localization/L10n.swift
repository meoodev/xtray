import Foundation

enum L10nKey: String, CaseIterable, Sendable {
    // Tabs
    case tabClipboard
    case tabFiles
    case tabConverter
    case tabFocus
    case tabBunny
    case tabText

    // Settings sections
    case settingsGeneral
    case settingsAnimation
    case settingsAppearance
    case settingsBehavior
    case settingsClipboard
    case settingsFiles
    case settingsBunny

    // Sidebar / Common
    case openIsland
    case reset
    case clear
    case delete
    case importAction
    case exportAction
    case language
    case settingsTooltip

    // Units & relative time
    case timeNow
    case unitSecondShort
    case unitMinuteShort
    case unitHourShort
    case unitDayShort

    // Status bar menu
    case menuToggleIsland
    case menuSettings
    case menuClearHistory
    case menuQuit

    // General
    case sectionConfig
    case configFileLabel
    case configSaved
    case configImported
    case configInvalidFile
    case configSaveError
    case configResetDone
    case sectionManagement
    case resetAllSettings
    case sectionAbout

    // Clipboard
    case searchPlaceholder
    case historyEmpty
    case pin
    case unpin
    case clearHistory
    case clipboardImage
    case clipboardColor

    // Files
    case dropFilesHere
    case releaseFiles
    case addFiles
    case clearShelf
    case revealInFinder
    case fileMissing
    case shelfFolder
    case shelfFile

    // Focus & Calendar
    case events
    case connectCalendar
    case noUpcomingEvents
    case done
    case calendarAllDay
    case calendarToday
    case calendarTomorrow
    case calendarEventFallback

    // Bunny
    case connectAPI
    case askAnything
    case askPlaceholder
    case thinking
    case commandLabel
    case runCommand
    case declineCommand
    case declined
    case copy
    case terminalActive
    case exitCodePrefix
    case bunnyPromptDownloads
    case bunnyPromptDiskSpace
    case bunnyPromptDesktop
    case bunnyErrorInvalidURL
    case bunnyErrorRequestBuild
    case bunnyErrorHTTPPrefix
    case bunnyErrorEmptyResponse
    case bunnyEmptyOutput

    // Converter
    case converterValuePlaceholder
    case converterCurrency
    case converterLength
    case converterWeight
    case converterTemperature
    case converterData
    case converterCSS

    // Animation presets
    case presetSmooth
    case presetSnappy
    case presetBouncy
    case presetCustomFem

    // Surface presets
    case surfaceSoftNotch
    case surfaceGraphite
    case surfacePureBlack
    case surfaceLight

    // Accent presets
    case accentNeutral
    case accentBlue
    case accentMint
    case accentAmber
    case accentLavender
    case presetCustomMasc

    // Contour modes / line styles
    case glowAccent
    case glowGradient
    case contourBoth
    case contourExpanded
    case contourCollapsed
    case lineSolid
    case lineDashed

    // Settings — Animation
    case sectionSpring
    case speed
    case damping
    case contentAnimation
    case sectionShapeAndSize
    case width
    case height
    case cornerRadius

    // Settings — Appearance
    case sectionBackground
    case theme
    case brightness
    case textContrast
    case sectionIslandColors
    case colorTop
    case colorBottom
    case colorCards
    case colorPrimaryText
    case colorSecondaryText
    case colorBorder
    case sectionAccent
    case colorLabel
    case palette
    case sectionContour
    case contour
    case contourColor
    case secondColor
    case lineStyle
    case topFade
    case thicknessExpanded
    case brightnessExpanded
    case colorMatchesExpanded
    case colorCollapsed
    case thicknessCollapsed
    case brightnessCollapsed
    case notchOffset
    case ambientTint
    case tintStrength
    case sectionShadow
    case softShadow
    case intensity
    case previewSample

    // Settings — Behavior
    case sectionHoverAndHide
    case hideWhenCollapsed
    case extendedHoverZone
    case openOnHover
    case openDelay
    case closeDelay
    case sectionNavigation
    case swipeSensitivity
    case sectionAfterCopy
    case autoCollapse
    case delay

    // Settings — Clipboard
    case sectionHistory
    case maxItems
    case pollInterval
    case ignorePasswords
    case sectionStorage
    case savedItemsPrefix

    // Settings — Files
    case sectionDragAndDrop
    case alwaysCopy
    case removeAfterDrag
    case shelfFilesPrefix

    // Settings — Bunny
    case sectionAPIConnection
    case modelLabel
    case sectionPrompt
    case systemPromptPlaceholder
    case sectionWorkMode
    case thinkingMode
    case terminalAccess
    case autoRunCommands

    // Updates
    case sectionUpdates
    case autoCheckUpdates
    case checkForUpdates
    case checkingUpdates
    case upToDate
    case updateAvailablePrefix
    case installUpdate
    case downloadingUpdate
    case installingUpdate
    case updateNotificationTitle
    case updateMenuItemPrefix
    case updateErrorPrefix

    // Text (dictation & translation)
    case textDictate
    case textStop
    case textTranscribing
    case textTranslate
    case textTranslating
    case textInputPlaceholder
    case textOutputPlaceholder
    case textCopied
    case textSwapLanguages
    case textModelsHint
    case textInstallModel
    case textModelNotInstalled
    case textShowOriginal
}

enum L10n {
    static func string(for key: L10nKey, language: AppLanguage) -> String {
        switch language {
        case .ru:
            return LocaleRU.strings[key] ?? key.rawValue
        case .en:
            return LocaleEN.strings[key] ?? key.rawValue
        }
    }
}
