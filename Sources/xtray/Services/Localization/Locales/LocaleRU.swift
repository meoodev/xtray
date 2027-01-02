import Foundation

enum LocaleRU {
    static let strings: [L10nKey: String] = [
        // Tabs
        .tabClipboard: "Буфер",
        .tabFiles: "Файлы",
        .tabConverter: "Конвертер",
        .tabFocus: "Фокус",
        .tabBunny: "Bunny",
        .tabText: "Текст",

        // Settings sections
        .settingsGeneral: "Общие",
        .settingsAnimation: "Анимация",
        .settingsAppearance: "Внешний вид",
        .settingsBehavior: "Поведение",
        .settingsClipboard: "Буфер",
        .settingsFiles: "Файлы",
        .settingsBunny: "Bunny",

        // Sidebar / Common
        .openIsland: "Открыть островок",
        .reset: "Сбросить",
        .clear: "Очистить",
        .delete: "Удалить",
        .importAction: "Импорт…",
        .exportAction: "Экспорт…",
        .language: "Язык",
        .settingsTooltip: "Настройки",

        // Units & relative time
        .timeNow: "сейчас",
        .unitSecondShort: "с",
        .unitMinuteShort: "м",
        .unitHourShort: "ч",
        .unitDayShort: "д",

        // Status bar menu
        .menuToggleIsland: "Показать / скрыть островок",
        .menuSettings: "Настройки…",
        .menuClearHistory: "Очистить историю",
        .menuQuit: "Выход",

        // General
        .sectionConfig: "Конфигурация Bunny",
        .configFileLabel: "Файл настроек JSON",
        .configSaved: "Конфиг сохранён",
        .configImported: "Конфиг импортирован",
        .configInvalidFile: "Неверный файл",
        .configSaveError: "Ошибка сохранения",
        .configResetDone: "Настройки сброшены",
        .sectionManagement: "Управление",
        .resetAllSettings: "Сбросить все настройки",
        .sectionAbout: "О приложении",

        // Clipboard
        .searchPlaceholder: "Поиск…",
        .historyEmpty: "История пуста",
        .pin: "Закрепить",
        .unpin: "Открепить",
        .clearHistory: "Очистить историю",
        .clipboardImage: "Изображение",
        .clipboardColor: "Цвет",

        // Files
        .dropFilesHere: "Перетащи файлы сюда",
        .releaseFiles: "Отпусти файлы",
        .addFiles: "Добавить файлы",
        .clearShelf: "Очистить полку",
        .revealInFinder: "Показать в Finder",
        .fileMissing: "Файл перемещён или удалён",
        .shelfFolder: "Папка",
        .shelfFile: "Файл",

        // Focus & Calendar
        .events: "События",
        .connectCalendar: "Подключить календарь",
        .noUpcomingEvents: "Ближайших событий нет",
        .done: "Готово",
        .calendarAllDay: "весь день",
        .calendarToday: "сегодня",
        .calendarTomorrow: "завтра",
        .calendarEventFallback: "Событие",

        // Bunny
        .connectAPI: "Подключить API",
        .askAnything: "Спроси что угодно…",
        .askPlaceholder: "Спроси Bunny…",
        .thinking: "Думаю…",
        .commandLabel: "Команда · zsh",
        .runCommand: "Выполнить",
        .declineCommand: "Отклонить",
        .declined: "Отменено",
        .copy: "Копировать",
        .terminalActive: "Терминал активен",
        .exitCodePrefix: "Код",
        .bunnyPromptDownloads: "Что в ~/Downloads?",
        .bunnyPromptDiskSpace: "Свободное место",
        .bunnyPromptDesktop: "Наведи порядок в ~/Desktop",
        .bunnyErrorInvalidURL: "Неверный URL API в настройках Bunny.",
        .bunnyErrorRequestBuild: "Не удалось сформировать запрос.",
        .bunnyErrorHTTPPrefix: "Ошибка HTTP",
        .bunnyErrorEmptyResponse: "Пустой ответ от API.",
        .bunnyEmptyOutput: "(пустой вывод)",

        // Converter
        .converterValuePlaceholder: "Значение",
        .converterCurrency: "Валюта",
        .converterLength: "Длина",
        .converterWeight: "Вес",
        .converterTemperature: "Темп.",
        .converterData: "Данные",
        .converterCSS: "CSS",

        // Animation presets
        .presetSmooth: "Плавная",
        .presetSnappy: "Чёткая",
        .presetBouncy: "Упругая",
        .presetCustomFem: "Своя",

        // Surface presets
        .surfaceSoftNotch: "Мягкий чёрный",
        .surfaceGraphite: "Графит",
        .surfacePureBlack: "Глубокий чёрный",
        .surfaceLight: "Светлая",

        // Accent presets
        .accentNeutral: "Нейтральный",
        .accentBlue: "Синий",
        .accentMint: "Мята",
        .accentAmber: "Янтарь",
        .accentLavender: "Сиреневый",
        .presetCustomMasc: "Свой",

        // Contour modes / line styles
        .glowAccent: "Акцент",
        .glowGradient: "Градиент",
        .contourBoth: "Всегда",
        .contourExpanded: "Раскрыт",
        .contourCollapsed: "Свёрнут",
        .lineSolid: "Сплошной",
        .lineDashed: "Пунктир",

        // Settings — Animation
        .sectionSpring: "Пружина",
        .speed: "Скорость",
        .damping: "Упругость",
        .contentAnimation: "Анимация содержимого",
        .sectionShapeAndSize: "Форма и размер",
        .width: "Ширина",
        .height: "Высота",
        .cornerRadius: "Скругление углов",

        // Settings — Appearance
        .sectionBackground: "Фон",
        .theme: "Тема",
        .brightness: "Яркость",
        .textContrast: "Контраст текста",
        .sectionIslandColors: "Цвета острова",
        .colorTop: "Верх фона",
        .colorBottom: "Низ фона",
        .colorCards: "Карточки",
        .colorPrimaryText: "Основной текст",
        .colorSecondaryText: "Второстепенный текст",
        .colorBorder: "Обводка",
        .sectionAccent: "Акцент",
        .colorLabel: "Цвет",
        .palette: "Палитра",
        .sectionContour: "Обводка контура",
        .contour: "Контур",
        .contourColor: "Цвет контура",
        .secondColor: "Второй цвет",
        .lineStyle: "Стиль линии",
        .topFade: "Затухание сверху",
        .thicknessExpanded: "Толщина (раскрыт)",
        .brightnessExpanded: "Яркость (раскрыт)",
        .colorMatchesExpanded: "Цвет как у раскрытого",
        .colorCollapsed: "Цвет (свёрнут)",
        .thicknessCollapsed: "Толщина (свёрнут)",
        .brightnessCollapsed: "Яркость (свёрнут)",
        .notchOffset: "Отступ от чёлки",
        .ambientTint: "Фоновый тинт",
        .tintStrength: "Сила тинта",
        .sectionShadow: "Тень",
        .softShadow: "Мягкая тень",
        .intensity: "Интенсивность",
        .previewSample: "Пример записи",

        // Settings — Behavior
        .sectionHoverAndHide: "Наведение и скрытие",
        .hideWhenCollapsed: "Скрывать в свёрнутом виде",
        .extendedHoverZone: "Расширенная зона наведения",
        .openOnHover: "Открывать при наведении",
        .openDelay: "Задержка открытия",
        .closeDelay: "Задержка закрытия",
        .sectionNavigation: "Навигация",
        .swipeSensitivity: "Чувствительность свайпа",
        .sectionAfterCopy: "После копирования",
        .autoCollapse: "Сворачивать автоматически",
        .delay: "Задержка",

        // Settings — Clipboard
        .sectionHistory: "История",
        .maxItems: "Максимум записей",
        .pollInterval: "Интервал проверки",
        .ignorePasswords: "Игнорировать пароли",
        .sectionStorage: "Хранилище",
        .savedItemsPrefix: "Сохранено записей:",

        // Settings — Files
        .sectionDragAndDrop: "Перетаскивание",
        .alwaysCopy: "Всегда копировать",
        .removeAfterDrag: "Удалять после перетаскивания",
        .shelfFilesPrefix: "Файлов на полке:",

        // Settings — Bunny
        .sectionAPIConnection: "Подключение API",
        .modelLabel: "Модель",
        .sectionPrompt: "Промпт",
        .systemPromptPlaceholder: "Системная инструкция…",
        .sectionWorkMode: "Режим работы",
        .thinkingMode: "Режим размышлений (thinking)",
        .terminalAccess: "Доступ к терминалу",
        .autoRunCommands: "Запускать без подтверждения",

        // Updates
        .sectionUpdates: "Обновления",
        .autoCheckUpdates: "Проверять обновления автоматически",
        .checkForUpdates: "Проверить обновления",
        .checkingUpdates: "Проверка…",
        .upToDate: "Установлена последняя версия",
        .updateAvailablePrefix: "Доступно обновление",
        .installUpdate: "Обновить",
        .downloadingUpdate: "Загрузка…",
        .installingUpdate: "Установка…",
        .updateNotificationTitle: "Обновление xtray",
        .updateMenuItemPrefix: "Обновить до",
        .updateErrorPrefix: "Ошибка:",

        // Text (dictation & translation)
        .textDictate: "Диктовать",
        .textStop: "Стоп",
        .textTranscribing: "Расшифровка…",
        .textTranslate: "Перевести",
        .textTranslating: "Перевод…",
        .textInputPlaceholder: "Надиктуйте или введите текст для перевода…",
        .textOutputPlaceholder: "Здесь появится перевод",
        .textCopied: "Скопировано",
        .textSwapLanguages: "Поменять языки",
        .textModelsHint: "Локальные модели: tinyasr и tinytranslate",
        .textInstallModel: "Установить",
        .textModelNotInstalled: "Модель не установлена",
        .textShowOriginal: "Оригинал"
    ]
}
