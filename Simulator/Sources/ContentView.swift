import SwiftUI

struct ContentView: View {
    @StateObject private var phone = PhoneState()
    @State private var showControlCenter = false
    @State private var bannerText: String? = nil
    @State private var bannerCount = 0
    @State private var now = Date()

    private let clockTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let bannerTimer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    private let bannerMessages = [
        "新しいメッセージが届きました",
        "リマインダー: そろそろ休憩の時間です",
        "天気: 明日は晴れの予報です",
        "メモが同期されました"
    ]

    var body: some View {
        ZStack {
            wallpaperView

            if phone.locked {
                LockScreenView(phone: phone, now: now)
                    .transition(.move(edge: .top))
            } else if let app = phone.openApp {
                appView(app)
                    .transition(.scale(scale: 0.85).combined(with: .opacity))
            } else {
                HomeScreenView(phone: phone, now: now)
                    .transition(.opacity)
            }

            VStack(spacing: 0) {
                StatusBarView(phone: phone, now: now, darkText: statusBarDark)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 10)
                            .onEnded { value in
                                if value.translation.height > 30 {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                        showControlCenter = true
                                    }
                                }
                            }
                    )
                Spacer()
                homeIndicator
            }

            if let banner = bannerText, !phone.locked {
                VStack {
                    bannerView(banner)
                        .padding(.top, 54)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(5)
            }

            if showControlCenter {
                ControlCenterView(phone: phone) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        showControlCenter = false
                    }
                }
                .transition(.move(edge: .top))
                .zIndex(10)
            }

            if phone.brightness < 1.0 {
                Color.black
                    .opacity((1.0 - phone.brightness) * 0.75)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .zIndex(20)
            }

            if phone.flashlightOn {
                Color.white
                    .opacity(0.92)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .zIndex(21)
            }
        }
        .preferredColorScheme(phone.darkMode ? .dark : .light)
        .onReceive(clockTimer) { value in now = value }
        .onReceive(bannerTimer) { _ in
            guard !phone.locked, !phone.doNotDisturb, bannerText == nil else { return }
            showBanner()
        }
        .onChange(of: phone.locked) { _, isLocked in
            if !isLocked {
                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                    if !phone.locked, !phone.doNotDisturb, bannerText == nil {
                        showBanner()
                    }
                }
            }
        }
    }

    private var statusBarDark: Bool {
        if phone.locked { return false }
        if let app = phone.openApp {
            return !(app == .camera || app == .photos || app == .weather || app == .music || app == .calculator)
        }
        return false
    }

    private var wallpaperView: some View {
        ZStack {
            LinearGradient(colors: phone.wallpaper.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle()
                .fill(Color.white.opacity(0.14))
                .frame(width: 340, height: 340)
                .offset(x: 130, y: -260)
                .blur(radius: 30)
            Circle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 280, height: 280)
                .offset(x: -140, y: 300)
                .blur(radius: 40)
        }
        .ignoresSafeArea()
    }

    private var homeIndicator: some View {
        Capsule()
            .fill(statusBarDark ? Color.black.opacity(0.7) : Color.white.opacity(0.9))
            .frame(width: 150, height: 5)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                if showControlCenter {
                    withAnimation { showControlCenter = false }
                } else if !phone.locked {
                    phone.goHome()
                }
            }
            .gesture(
                DragGesture(minimumDistance: 8)
                    .onEnded { value in
                        if value.translation.height < -25 {
                            if showControlCenter {
                                withAnimation { showControlCenter = false }
                            } else if phone.locked {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
                                    phone.locked = false
                                }
                            } else {
                                phone.goHome()
                            }
                        }
                    }
            )
    }

    private func bannerView(_ text: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(LinearGradient(colors: [.green, .mint], startPoint: .top, endPoint: .bottom))
                    .frame(width: 42, height: 42)
                Image(systemName: "message.fill")
                    .foregroundColor(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text("メッセージ").font(.headline)
                    Spacer()
                    Text("今").font(.caption).foregroundColor(.secondary)
                }
                Text(text).font(.subheadline).lineLimit(2)
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
        .shadow(radius: 12)
        .padding(.horizontal, 12)
        .onTapGesture {
            withAnimation { bannerText = nil }
            phone.launch(.messages)
        }
        .gesture(
            DragGesture(minimumDistance: 10).onEnded { value in
                if value.translation.height < -15 {
                    withAnimation { bannerText = nil }
                }
            }
        )
    }

    private func showBanner() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            bannerText = bannerMessages[bannerCount % bannerMessages.count]
        }
        bannerCount += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            withAnimation { bannerText = nil }
        }
    }

    @ViewBuilder
    private func appView(_ app: MiniApp) -> some View {
        switch app {
        case .calculator: CalculatorView()
        case .notes: NotesView()
        case .clock: ClockView()
        case .settings: SettingsView(phone: phone)
        case .photos: PhotosView(phone: phone)
        case .weather: WeatherView()
        case .camera: CameraView(phone: phone)
        case .calendar: CalendarView()
        case .reminders: RemindersView()
        case .music: MusicView()
        case .phone: PhoneCallView()
        case .messages: MessagesView()
        case .browser: BrowserView()
        }
    }
}

struct StatusBarView: View {
    @ObservedObject var phone: PhoneState
    let now: Date
    let darkText: Bool

    var body: some View {
        HStack {
            Text(timeString(now))
                .font(.system(size: 16, weight: .semibold))
                .frame(width: 80, alignment: .leading)
            Spacer()
            Capsule()
                .fill(Color.black)
                .frame(width: 110, height: 28)
            Spacer()
            HStack(spacing: 6) {
                if phone.airplaneMode {
                    Image(systemName: "airplane")
                } else {
                    Image(systemName: "cellularbars")
                }
                if phone.wifiOn && !phone.airplaneMode {
                    Image(systemName: "wifi")
                }
                if phone.doNotDisturb {
                    Image(systemName: "moon.fill")
                }
                HStack(spacing: 3) {
                    Text("82%").font(.system(size: 13, weight: .medium))
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(foreground.opacity(0.5), lineWidth: 1)
                            .frame(width: 25, height: 12)
                        RoundedRectangle(cornerRadius: 2.5)
                            .fill(foreground)
                            .frame(width: 19, height: 8)
                            .padding(.leading, 2)
                    }
                }
            }
            .font(.system(size: 14, weight: .semibold))
            .frame(width: 130, alignment: .trailing)
        }
        .foregroundColor(foreground)
        .padding(.horizontal, 22)
        .padding(.top, 6)
    }

    private var foreground: Color {
        darkText ? .primary : .white
    }
}

struct LockScreenView: View {
    @ObservedObject var phone: PhoneState
    let now: Date
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 6) {
            Spacer().frame(height: 70)
            Image(systemName: "lock.fill")
                .font(.system(size: 22))
                .foregroundColor(.white.opacity(0.9))
            Text(dateString(now))
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.white.opacity(0.95))
            Text(timeString(now))
                .font(.system(size: 86, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Spacer()
            HStack {
                lockButton(symbol: phone.flashlightOn ? "flashlight.on.fill" : "flashlight.off.fill") {
                    phone.flashlightOn.toggle()
                }
                Spacer()
                lockButton(symbol: "camera.fill") {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
                        phone.locked = false
                    }
                    phone.launch(.camera)
                }
            }
            .padding(.horizontal, 46)
            Text("上にスワイプして開く")
                .font(.footnote.weight(.medium))
                .foregroundColor(.white.opacity(0.85))
                .padding(.bottom, 34)
        }
        .offset(y: dragOffset)
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = min(0, value.translation.height)
                }
                .onEnded { value in
                    if value.translation.height < -70 {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
                            phone.locked = false
                            dragOffset = 0
                        }
                    } else {
                        withAnimation(.spring()) { dragOffset = 0 }
                    }
                }
        )
    }

    private func lockButton(symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 20))
                .foregroundColor(.white)
                .frame(width: 54, height: 54)
                .background(Color.black.opacity(0.35), in: Circle())
        }
    }
}

struct HomeScreenView: View {
    @ObservedObject var phone: PhoneState
    let now: Date
    @State private var page = 0

    private let pageApps: [[MiniApp]] = [
        [.weather, .calendar, .photos, .camera, .clock, .notes, .reminders, .calculator, .music, .browser, .messages, .settings],
        [.phone, .weather, .notes, .clock, .photos, .music, .calendar, .reminders]
    ]
    private let dockApps: [MiniApp] = [.phone, .browser, .messages, .music]

    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 56)
            widget
                .padding(.horizontal, 20)
            TabView(selection: $page) {
                ForEach(pageApps.indices, id: \.self) { index in
                    appGrid(pageApps[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            dock
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
        }
    }

    private var widget: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(dateString(now))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white.opacity(0.9))
                Text(timeString(now))
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            Spacer()
            VStack(spacing: 2) {
                Image(systemName: "sun.max.fill")
                    .font(.system(size: 30))
                    .foregroundColor(.yellow)
                Text("24° 晴れ")
                    .font(.headline)
                    .foregroundColor(.white)
                Text("東京")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.85))
            }
        }
        .padding(18)
        .background(Color.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 26))
        .overlay(RoundedRectangle(cornerRadius: 26).stroke(Color.white.opacity(0.25), lineWidth: 1))
        .onTapGesture { phone.launch(.weather) }
    }

    private func appGrid(_ apps: [MiniApp]) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 18), count: 4), spacing: 24) {
            ForEach(apps) { app in
                AppIconView(app: app) { phone.launch(app) }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 26)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private var dock: some View {
        HStack(spacing: 22) {
            ForEach(dockApps) { app in
                AppIconView(app: app, showTitle: false) { phone.launch(app) }
            }
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.22), in: RoundedRectangle(cornerRadius: 32))
    }
}

struct AppIconView: View {
    let app: MiniApp
    var showTitle = true
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack {
                    RoundedRectangle(cornerRadius: 15)
                        .fill(LinearGradient(colors: app.colors, startPoint: .top, endPoint: .bottom))
                        .frame(width: 62, height: 62)
                        .shadow(color: .black.opacity(0.22), radius: 4, y: 2)
                    if app == .calendar {
                        VStack(spacing: 0) {
                            Text(weekdayShort)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.red)
                            Text(dayNumber)
                                .font(.system(size: 30, weight: .light))
                                .foregroundColor(.black)
                        }
                    } else if app == .clock {
                        ClockIconView()
                    } else {
                        Image(systemName: app.symbol)
                            .font(.system(size: 30, weight: .medium))
                            .foregroundColor(app.iconForeground)
                    }
                }
                if showTitle {
                    Text(app.title)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                        .lineLimit(1)
                }
            }
            .scaleEffect(pressed ? 0.9 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in pressed = true }
                .onEnded { _ in pressed = false }
        )
    }

    private var weekdayShort: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "EEE"
        return f.string(from: Date())
    }

    private var dayNumber: String {
        "\(Calendar.current.component(.day, from: Date()))"
    }
}

struct ClockIconView: View {
    @State private var now = Date()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Circle().fill(Color.white).frame(width: 50, height: 50)
            ForEach(0..<12, id: \.self) { i in
                Capsule()
                    .fill(Color.black.opacity(0.7))
                    .frame(width: 2, height: 5)
                    .offset(y: -20)
                    .rotationEffect(.degrees(Double(i) * 30))
            }
            hand(length: 13, width: 3.5, angle: hourAngle, color: .black)
            hand(length: 19, width: 2.5, angle: minuteAngle, color: .black)
            hand(length: 21, width: 1.2, angle: secondAngle, color: .orange)
            Circle().fill(Color.orange).frame(width: 5, height: 5)
        }
        .onReceive(timer) { now = $0 }
    }

    private func hand(length: CGFloat, width: CGFloat, angle: Double, color: Color) -> some View {
        Capsule()
            .fill(color)
            .frame(width: width, height: length)
            .offset(y: -length / 2)
            .rotationEffect(.degrees(angle))
    }

    private var hourAngle: Double {
        let c = Calendar.current.dateComponents([.hour, .minute], from: now)
        return Double((c.hour ?? 0) % 12) * 30 + Double(c.minute ?? 0) * 0.5
    }
    private var minuteAngle: Double {
        Double(Calendar.current.component(.minute, from: now)) * 6
    }
    private var secondAngle: Double {
        Double(Calendar.current.component(.second, from: now)) * 6
    }
}

struct ControlCenterView: View {
    @ObservedObject var phone: PhoneState
    let close: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture { close() }
            VStack(spacing: 18) {
                Spacer().frame(height: 54)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 4), spacing: 16) {
                    toggle(symbol: "airplane", label: "機内モード", on: phone.airplaneMode, color: .orange) {
                        phone.airplaneMode.toggle()
                    }
                    toggle(symbol: "wifi", label: "Wi-Fi", on: phone.wifiOn && !phone.airplaneMode, color: .blue) {
                        phone.wifiOn.toggle()
                    }
                    toggle(symbol: "antenna.radiowaves.left.and.right", label: "Bluetooth", on: phone.bluetoothOn, color: .blue) {
                        phone.bluetoothOn.toggle()
                    }
                    toggle(symbol: "moon.fill", label: "集中モード", on: phone.doNotDisturb, color: .indigo) {
                        phone.doNotDisturb.toggle()
                    }
                    toggle(symbol: phone.flashlightOn ? "flashlight.on.fill" : "flashlight.off.fill", label: "ライト", on: phone.flashlightOn, color: .gray) {
                        phone.flashlightOn.toggle()
                    }
                    toggle(symbol: "camera.fill", label: "カメラ", on: false, color: .gray) {
                        close()
                        phone.locked = false
                        phone.launch(.camera)
                    }
                    toggle(symbol: "calculator", label: "電卓", on: false, color: .gray) {
                        close()
                        phone.locked = false
                        phone.launch(.calculator)
                    }
                    toggle(symbol: phone.darkMode ? "moon.circle.fill" : "sun.max.fill", label: "ダーク", on: phone.darkMode, color: .purple) {
                        phone.darkMode.toggle()
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "sun.max.fill")
                        Text("明るさ").font(.headline)
                        Spacer()
                        Text("\(Int(phone.brightness * 100))%")
                            .foregroundColor(.secondary)
                    }
                    Slider(value: $phone.brightness, in: 0.25...1.0)
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24))
                Spacer()
            }
            .padding(.horizontal, 22)
            .gesture(
                DragGesture(minimumDistance: 12).onEnded { value in
                    if value.translation.height < -30 { close() }
                }
            )
        }
    }

    private func toggle(symbol: String, label: String, on: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(on ? color : Color.white.opacity(0.28))
                        .frame(width: 58, height: 58)
                    Image(systemName: symbol)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                }
                Text(label)
                    .font(.caption2.weight(.medium))
                    .foregroundColor(.white)
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
    }
}
