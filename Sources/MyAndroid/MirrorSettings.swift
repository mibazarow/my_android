import Foundation

/// Настройки зеркалирования.
///
/// Осознанно минимальные: разрешение, частота кадров и режим «не гасить экран»
/// зашиты в константы. Пользователю остаётся один переключатель — поверх окон.
struct MirrorSettings: Codable, Equatable {

    // MARK: - Зашитые параметры

    /// Всегда 1920 px по длинной стороне. Окно при этом свободно тянется мышью:
    /// scrcpy масштабирует картинку под размер окна сам.
    static let maxSize = 1920
    /// Всегда 60 кадров.
    static let maxFPS = 60
    /// H.264: у него аппаратное декодирование на macOS через VideoToolbox
    /// и самый отзывчивый аппаратный энкодер на стороне телефона.
    /// H.265 жмёт сильнее, но даёт большую задержку — при 1080p60 это заметно.
    static let videoCodec = "h264"

    // MARK: - Пользовательские настройки

    /// Держать окно телефона поверх остальных окон.
    var alwaysOnTop: Bool = false

    // MARK: - Аргументы scrcpy

    func arguments(serial: String?) -> [String] {
        var args: [String] = [
            "--max-size", String(Self.maxSize),
            "--max-fps", String(Self.maxFPS),
            "--video-codec", Self.videoCodec,
            "--stay-awake",
            // Звук с телефона не захватываем и не пересылаем на Mac.
            // Иначе scrcpy забирает аудиовыход телефона (AudioRecord с
            // REMOTE_SUBMIX), и звук на самом телефоне пропадает.
            // Музыка, видео и звонки должны играть как обычно, на телефоне.
            "--no-audio",
            // Текст с клавиатуры Mac уходит в телефон текстовым событием,
            // а не скан-кодом. Иначе Android подставляет символ по своей
            // US-раскладке, и кириллица теряется. В режиме TEXT буквы,
            // цифры и пунктуация приходят как есть, а спецклавиши
            // (стрелки, Tab, Enter, Ctrl+…) по-прежнему идут key events.
            "--prefer-text",
            // Ни --shortcut-mod, ни --legacy-paste здесь быть не должно.
            //
            // Проверено живьём: с этими двумя флагами сессия scrcpy на
            // Android 16 перестаёт принимать текст вообще — ни набор с
            // клавиатуры Mac, ни вставку буфера. Тот же движок, запущенный
            // без них, печатает и вставляет нормально. Дефолтный модификатор
            // шорткатов (LAlt) scrcpy включает сам, отдельной строки не нужно.

            // Заголовок окна — чтобы в списке окон было понятно, что это телефон.
            "--window-title", "Android-S",
            // Куда scrcpy кладёт файлы, перетащенные на окно телефона.
            // Download предсказуем: его видно в любом файловом менеджере.
            "--push-target", "/sdcard/Download/",
        ]

        if alwaysOnTop {
            args.append("--always-on-top")
        }
        if let serial, !serial.isEmpty {
            args += ["--serial", serial]
        }

        return args
    }

    // MARK: - Хранение

    private static let defaultsKey = "MirrorSettings.v2"

    static func load() -> MirrorSettings {
        guard let data = UserDefaults.standard.data(forKey: defaultsKey),
              let decoded = try? JSONDecoder().decode(MirrorSettings.self, from: data)
        else {
            return MirrorSettings()
        }
        return decoded
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: Self.defaultsKey)
    }
}