import SwiftUI

struct AppHeader: View {
    let title: String
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 32, weight: .bold))
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 58)
        .padding(.bottom, 8)
    }
}

// MARK: - 電卓

struct CalculatorView: View {
    @State private var display = "0"
    @State private var accumulator: Double? = nil
    @State private var pendingOp: String? = nil
    @State private var typing = false
    @State private var expression = ""

    private let rows: [[String]] = [
        ["AC", "+/-", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "-"],
        ["1", "2", "3", "+"],
        ["0", ".", "="]
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 14) {
                Spacer()
                Text(expression.isEmpty ? " " : expression)
                    .font(.title3)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.horizontal, 28)
                Text(display)
                    .font(.system(size: 76, weight: .light))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.horizontal, 28)
                ForEach(rows, id: \.self) { row in
                    HStack(spacing: 14) {
                        ForEach(row, id: \.self) { key in
                            keyButton(key)
                        }
                    }
                    .padding(.horizontal, 18)
                }
                Spacer().frame(height: 36)
            }
        }
    }

    private func keyButton(_ key: String) -> some View {
        Button {
            press(key)
        } label: {
            Text(key)
                .font(.system(size: 30, weight: .medium))
                .foregroundColor(keyColor(key).foreground)
                .frame(maxWidth: .infinity)
                .frame(height: 76)
                .background(keyColor(key).background, in: RoundedRectangle(cornerRadius: 38))
        }
        .buttonStyle(.plain)
    }

    private func keyColor(_ key: String) -> (background: Color, foreground: Color) {
        if ["÷", "×", "-", "+", "="].contains(key) {
            return (pendingOp == key && !typing ? .white : .orange,
                    pendingOp == key && !typing ? .orange : .white)
        }
        if ["AC", "+/-", "%"].contains(key) {
            return (Color(white: 0.65), .black)
        }
        return (Color(white: 0.2), .white)
    }

    private func press(_ key: String) {
        switch key {
        case "AC":
            display = "0"; accumulator = nil; pendingOp = nil; typing = false; expression = ""
        case "+/-":
            if let v = Double(display) { display = format(-v) }
        case "%":
            if let v = Double(display) { display = format(v / 100) }
        case ".":
            if !typing { display = "0."; typing = true }
            else if !display.contains(".") { display += "." }
        case "÷", "×", "-", "+":
            applyPending()
            accumulator = Double(display)
            pendingOp = key
            typing = false
            expression = "\(display) \(key)"
        case "=":
            applyPending()
            pendingOp = nil
            typing = false
            expression = ""
        default:
            if !typing || display == "0" {
                display = key
                typing = true
            } else if display.count < 12 {
                display += key
            }
        }
    }

    private func applyPending() {
        guard let op = pendingOp, let acc = accumulator, let cur = Double(display) else { return }
        let result: Double
        switch op {
        case "+": result = acc + cur
        case "-": result = acc - cur
        case "×": result = acc * cur
        case "÷": result = cur == 0 ? Double.nan : acc / cur
        default: result = cur
        }
        display = result.isNaN ? "エラー" : format(result)
        accumulator = result.isNaN ? nil : result
    }

    private func format(_ v: Double) -> String {
        if v == v.rounded() && abs(v) < 1e12 {
            return String(Int(v))
        }
        var s = String(format: "%.8f", v)
        while s.hasSuffix("0") { s.removeLast() }
        if s.hasSuffix(".") { s.removeLast() }
        return s
    }
}

// MARK: - メモ

struct NoteItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var body: String
    var updated: Date
}

struct NotesView: View {
    @State private var notes: [NoteItem] = []
    @State private var editing: NoteItem? = nil
    @State private var search = ""

    private let storageKey = "simulator.notes.v1"

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text("メモ").font(.system(size: 32, weight: .bold))
                    Spacer()
                    Button {
                        let note = NoteItem(title: "", body: "", updated: Date())
                        notes.insert(note, at: 0)
                        editing = note
                        save()
                    } label: {
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 22))
                            .foregroundColor(.orange)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 58)
                .padding(.bottom, 8)

                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("検索", text: $search)
                }
                .padding(10)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 20)
                .padding(.bottom, 10)

                if filtered.isEmpty {
                    Spacer()
                    Image(systemName: "note.text")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("メモがありません")
                        .foregroundColor(.secondary)
                        .padding(.top, 8)
                    Spacer()
                } else {
                    List {
                        ForEach(filtered) { note in
                            Button {
                                editing = note
                            } label: {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(note.title.isEmpty ? "新規メモ" : note.title)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                        .lineLimit(1)
                                    Text(note.body.isEmpty ? "本文なし" : note.body)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                    Text(note.updated, style: .date)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .onDelete { offsets in
                            let targets = offsets.map { filtered[$0].id }
                            notes.removeAll { targets.contains($0.id) }
                            save()
                        }
                    }
                    .listStyle(.plain)
                }
                Spacer().frame(height: 24)
            }
        }
        .sheet(item: $editing) { note in
            NoteEditorView(note: note) { updated in
                if let index = notes.firstIndex(where: { $0.id == updated.id }) {
                    notes[index] = updated
                }
                notes.sort { $0.updated > $1.updated }
                save()
            }
        }
        .onAppear { load() }
    }

    private var filtered: [NoteItem] {
        if search.isEmpty { return notes }
        return notes.filter { $0.title.contains(search) || $0.body.contains(search) }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(notes) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard notes.isEmpty else { return }
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([NoteItem].self, from: data) {
            notes = decoded
        } else {
            notes = [
                NoteItem(title: "買い物リスト", body: "牛乳、卵、パン", updated: Date()),
                NoteItem(title: "アイデア", body: "次の動画のネタを考える", updated: Date().addingTimeInterval(-3600))
            ]
        }
    }
}

struct NoteEditorView: View {
    @State var note: NoteItem
    let onSave: (NoteItem) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                TextField("タイトル", text: $note.title)
                    .font(.title2.bold())
                TextEditor(text: $note.body)
                    .font(.body)
            }
            .padding(20)
            .navigationTitle("メモ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") {
                        note.updated = Date()
                        onSave(note)
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - 時計

struct ClockView: View {
    @State private var tab = 0

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 0) {
                AppHeader(title: "時計")
                Picker("", selection: $tab) {
                    Text("世界時計").tag(0)
                    Text("ストップウォッチ").tag(1)
                    Text("タイマー").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.bottom, 12)

                if tab == 0 {
                    WorldClockView()
                } else if tab == 1 {
                    StopwatchView()
                } else {
                    TimerView()
                }
                Spacer().frame(height: 24)
            }
        }
    }
}

struct WorldClockView: View {
    @State private var now = Date()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let cities: [(String, String)] = [
        ("東京", "Asia/Tokyo"),
        ("ソウル", "Asia/Seoul"),
        ("ロンドン", "Europe/London"),
        ("パリ", "Europe/Paris"),
        ("ニューヨーク", "America/New_York"),
        ("ロサンゼルス", "America/Los_Angeles"),
        ("シドニー", "Australia/Sydney")
    ]

    var body: some View {
        List(cities, id: \.0) { city in
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(city.0).font(.title3)
                    Text(offsetLabel(city.1))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text(cityTime(city.1))
                    .font(.system(size: 36, weight: .light, design: .rounded))
            }
            .padding(.vertical, 4)
        }
        .listStyle(.plain)
        .onReceive(timer) { now = $0 }
    }

    private func cityTime(_ zone: String) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "H:mm"
        f.timeZone = TimeZone(identifier: zone)
        return f.string(from: now)
    }

    private func offsetLabel(_ zone: String) -> String {
        guard let tz = TimeZone(identifier: zone) else { return "" }
        let diff = (tz.secondsFromGMT(for: now) - TimeZone(identifier: "Asia/Tokyo")!.secondsFromGMT(for: now)) / 3600
        if diff == 0 { return "今日" }
        return diff > 0 ? "今日、+\(diff)時間" : "今日、\(diff)時間"
    }
}

struct StopwatchView: View {
    @State private var elapsed: TimeInterval = 0
    @State private var running = false
    @State private var laps: [TimeInterval] = []
    private let timer = Timer.publish(every: 0.01, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 28) {
            Text(format(elapsed))
                .font(.system(size: 64, weight: .light, design: .monospaced))
                .padding(.top, 30)
            HStack(spacing: 60) {
                circleButton(running ? "ラップ" : "リセット", color: .gray) {
                    if running {
                        laps.insert(elapsed, at: 0)
                    } else {
                        elapsed = 0
                        laps = []
                    }
                }
                circleButton(running ? "停止" : "開始", color: running ? .red : .green) {
                    running.toggle()
                }
            }
            List(Array(laps.enumerated()), id: \.offset) { index, lap in
                HStack {
                    Text("ラップ \(laps.count - index)")
                    Spacer()
                    Text(format(lap)).font(.system(.body, design: .monospaced))
                }
            }
            .listStyle(.plain)
        }
        .onReceive(timer) { _ in
            if running { elapsed += 0.01 }
        }
    }

    private func circleButton(_ label: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.headline)
                .foregroundColor(color)
                .frame(width: 88, height: 88)
                .background(color.opacity(0.15), in: Circle())
        }
        .buttonStyle(.plain)
    }

    private func format(_ t: TimeInterval) -> String {
        let minutes = Int(t) / 60
        let seconds = Int(t) % 60
        let centis = Int((t - floor(t)) * 100)
        return String(format: "%02d:%02d.%02d", minutes, seconds, centis)
    }
}

struct TimerView: View {
    @State private var minutes = 5
    @State private var remaining: TimeInterval = 300
    @State private var running = false
    @State private var finished = false
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 26) {
            ZStack {
                Circle()
                    .stroke(Color.orange.opacity(0.2), lineWidth: 10)
                    .frame(width: 240, height: 240)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.orange, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 240, height: 240)
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 4) {
                    Text(finished ? "終了！" : format(remaining))
                        .font(.system(size: 52, weight: .light, design: .rounded))
                    if finished {
                        Image(systemName: "bell.fill")
                            .foregroundColor(.orange)
                    }
                }
            }
            .padding(.top, 24)

            if !running && !finished {
                Stepper("時間: \(minutes)分", value: $minutes, in: 1...60)
                    .padding(.horizontal, 40)
                    .onChange(of: minutes) { _, newValue in
                        remaining = TimeInterval(newValue * 60)
                    }
            }

            HStack(spacing: 24) {
                Button("キャンセル") {
                    running = false
                    finished = false
                    remaining = TimeInterval(minutes * 60)
                }
                .buttonStyle(.bordered)
                Button(running ? "一時停止" : (finished ? "もう一度" : "開始")) {
                    if finished {
                        finished = false
                        remaining = TimeInterval(minutes * 60)
                    }
                    running.toggle()
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
            }
            Spacer()
        }
        .onReceive(timer) { _ in
            guard running else { return }
            if remaining > 0 {
                remaining -= 1
                if remaining == 0 {
                    running = false
                    finished = true
                }
            }
        }
    }

    private var progress: CGFloat {
        let total = TimeInterval(minutes * 60)
        guard total > 0 else { return 0 }
        return CGFloat(remaining / total)
    }

    private func format(_ t: TimeInterval) -> String {
        String(format: "%02d:%02d", Int(t) / 60, Int(t) % 60)
    }
}

// MARK: - 設定

struct SettingsView: View {
    @ObservedObject var phone: PhoneState

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            VStack(spacing: 0) {
                AppHeader(title: "設定")
                Form {
                    Section {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(LinearGradient(colors: [.blue, .purple], startPoint: .top, endPoint: .bottom))
                                    .frame(width: 56, height: 56)
                                Text("hy")
                                    .font(.title2.bold())
                                    .foregroundColor(.white)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text("hyou").font(.title3.bold())
                                Text("シミュレーターアカウント")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Section("壁紙") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(wallpapers) { wp in
                                    Button {
                                        phone.wallpaperIndex = wp.id
                                    } label: {
                                        VStack(spacing: 6) {
                                            RoundedRectangle(cornerRadius: 16)
                                                .fill(LinearGradient(colors: wp.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                                                .frame(width: 64, height: 110)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 16)
                                                        .stroke(phone.wallpaperIndex == wp.id ? Color.blue : Color.clear, lineWidth: 3)
                                                )
                                            Text(wp.name)
                                                .font(.caption)
                                                .foregroundColor(.primary)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 6)
                        }
                    }

                    Section("画面表示") {
                        Toggle(isOn: $phone.darkMode) {
                            Label("ダークモード", systemImage: "moon.fill")
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Label("明るさ", systemImage: "sun.max.fill")
                                Spacer()
                                Text("\(Int(phone.brightness * 100))%")
                                    .foregroundColor(.secondary)
                            }
                            Slider(value: $phone.brightness, in: 0.25...1.0)
                        }
                    }

                    Section("通信") {
                        Toggle(isOn: $phone.airplaneMode) {
                            Label("機内モード", systemImage: "airplane")
                        }
                        Toggle(isOn: $phone.wifiOn) {
                            Label("Wi-Fi", systemImage: "wifi")
                        }
                        Toggle(isOn: $phone.bluetoothOn) {
                            Label("Bluetooth", systemImage: "antenna.radiowaves.left.and.right")
                        }
                        Toggle(isOn: $phone.doNotDisturb) {
                            Label("集中モード", systemImage: "moon.fill")
                        }
                    }

                    Section("情報") {
                        LabeledContent("機種名", value: "シミュレーターPhone")
                        LabeledContent("バージョン", value: "1.0")
                        LabeledContent("容量", value: "256 GB")
                        LabeledContent("空き容量", value: "181.4 GB")
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
    }
}
