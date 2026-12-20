import SwiftUI

enum MiniApp: String, CaseIterable, Identifiable {
    case weather, calendar, photos, camera
    case clock, notes, reminders, calculator
    case music, browser, messages, settings
    case phone

    var id: String { rawValue }

    var title: String {
        switch self {
        case .weather: return "天気"
        case .calendar: return "カレンダー"
        case .photos: return "写真"
        case .camera: return "カメラ"
        case .clock: return "時計"
        case .notes: return "メモ"
        case .reminders: return "リマインダー"
        case .calculator: return "電卓"
        case .music: return "音楽"
        case .browser: return "ブラウザ"
        case .messages: return "メッセージ"
        case .settings: return "設定"
        case .phone: return "電話"
        }
    }

    var symbol: String {
        switch self {
        case .weather: return "cloud.sun.fill"
        case .calendar: return "calendar"
        case .photos: return "photo.on.rectangle.angled"
        case .camera: return "camera.fill"
        case .clock: return "clock.fill"
        case .notes: return "note.text"
        case .reminders: return "checklist"
        case .calculator: return "plus.forwardslash.minus"
        case .music: return "music.note"
        case .browser: return "safari.fill"
        case .messages: return "message.fill"
        case .settings: return "gearshape.fill"
        case .phone: return "phone.fill"
        }
    }

    var colors: [Color] {
        switch self {
        case .weather: return [.blue, .cyan]
        case .calendar: return [.white, Color(white: 0.92)]
        case .photos: return [.white, Color(white: 0.92)]
        case .camera: return [Color(white: 0.85), Color(white: 0.6)]
        case .clock: return [.black, Color(white: 0.2)]
        case .notes: return [.yellow, .orange]
        case .reminders: return [.white, Color(white: 0.92)]
        case .calculator: return [Color(white: 0.25), .black]
        case .music: return [.pink, .red]
        case .browser: return [.white, Color(white: 0.92)]
        case .messages: return [.green, Color(red: 0.1, green: 0.8, blue: 0.3)]
        case .settings: return [Color(white: 0.75), Color(white: 0.5)]
        case .phone: return [.green, Color(red: 0.1, green: 0.75, blue: 0.25)]
        }
    }

    var iconForeground: Color {
        switch self {
        case .calendar: return .red
        case .photos: return .orange
        case .camera: return .black
        case .reminders: return .orange
        case .browser: return .blue
        default: return .white
        }
    }
}

struct Wallpaper: Identifiable {
    let id: Int
    let name: String
    let colors: [Color]
}

let wallpapers: [Wallpaper] = [
    Wallpaper(id: 0, name: "深海", colors: [Color(red: 0.02, green: 0.1, blue: 0.35), Color(red: 0.0, green: 0.45, blue: 0.6), Color(red: 0.1, green: 0.85, blue: 0.75)]),
    Wallpaper(id: 1, name: "夕焼け", colors: [Color(red: 0.35, green: 0.05, blue: 0.45), Color(red: 0.9, green: 0.3, blue: 0.35), Color(red: 1.0, green: 0.65, blue: 0.25)]),
    Wallpaper(id: 2, name: "森", colors: [Color(red: 0.02, green: 0.2, blue: 0.12), Color(red: 0.05, green: 0.5, blue: 0.3), Color(red: 0.55, green: 0.9, blue: 0.45)]),
    Wallpaper(id: 3, name: "夜空", colors: [.black, Color(red: 0.08, green: 0.05, blue: 0.3), Color(red: 0.3, green: 0.15, blue: 0.6)]),
    Wallpaper(id: 4, name: "桜", colors: [Color(red: 0.55, green: 0.2, blue: 0.45), Color(red: 0.95, green: 0.5, blue: 0.65), Color(red: 1.0, green: 0.85, blue: 0.8)]),
    Wallpaper(id: 5, name: "砂漠", colors: [Color(red: 0.45, green: 0.25, blue: 0.08), Color(red: 0.85, green: 0.55, blue: 0.2), Color(red: 1.0, green: 0.85, blue: 0.55)])
]

final class PhoneState: ObservableObject {
    @Published var locked = true
    @Published var openApp: MiniApp? = nil
    @Published var wallpaperIndex = 0
    @Published var darkMode = false
    @Published var brightness: Double = 1.0
    @Published var airplaneMode = false
    @Published var wifiOn = true
    @Published var bluetoothOn = true
    @Published var flashlightOn = false
    @Published var doNotDisturb = false
    @Published var capturedPhotoSeeds: [Int] = []

    var wallpaper: Wallpaper { wallpapers[wallpaperIndex] }

    func goHome() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            openApp = nil
        }
    }

    func launch(_ app: MiniApp) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            openApp = app
        }
    }
}

func timeString(_ date: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "ja_JP")
    f.dateFormat = "H:mm"
    return f.string(from: date)
}

func dateString(_ date: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "ja_JP")
    f.dateFormat = "M月d日 EEEE"
    return f.string(from: date)
}
