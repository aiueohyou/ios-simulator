import SwiftUI

// MARK: - 音楽

struct Track: Identifiable {
    let id: Int
    let title: String
    let artist: String
    let duration: TimeInterval
    let colors: [Color]
}

let tracks: [Track] = [
    Track(id: 0, title: "夜のドライブ", artist: "Neon Coast", duration: 214, colors: [.indigo, .purple]),
    Track(id: 1, title: "朝の光", artist: "Sora Fields", duration: 187, colors: [.orange, .yellow]),
    Track(id: 2, title: "雨上がりの駅", artist: "Blue Platform", duration: 243, colors: [.blue, .cyan]),
    Track(id: 3, title: "星屑ワルツ", artist: "Luna Trio", duration: 198, colors: [.black, .indigo]),
    Track(id: 4, title: "夏の風", artist: "Palm Days", duration: 176, colors: [.teal, .green])
]

struct MusicView: View {
    @State private var currentIndex = 0
    @State private var playing = false
    @State private var position: TimeInterval = 0
    @State private var shuffle = false
    @State private var repeatOne = false
    @State private var liked: Set<Int> = []
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var track: Track { tracks[currentIndex] }

    var body: some View {
        ZStack {
            LinearGradient(colors: [track.colors[0].opacity(0.85), .black],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer().frame(height: 52)
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(LinearGradient(colors: track.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 280, height: 280)
                        .shadow(radius: 24)
                    Image(systemName: "music.note")
                        .font(.system(size: 110))
                        .foregroundColor(.white.opacity(0.9))
                    if playing {
                        HStack(spacing: 5) {
                            ForEach(0..<5, id: \.self) { i in
                                Capsule()
                                    .fill(Color.white)
                                    .frame(width: 5, height: barHeight(i))
                            }
                        }
                        .offset(y: 105)
                    }
                }
                .scaleEffect(playing ? 1.0 : 0.92)
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: playing)

                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(track.title)
                            .font(.title2.bold())
                            .foregroundColor(.white)
                        Text(track.artist)
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    Button {
                        if liked.contains(track.id) {
                            liked.remove(track.id)
                        } else {
                            liked.insert(track.id)
                        }
                    } label: {
                        Image(systemName: liked.contains(track.id) ? "heart.fill" : "heart")
                            .font(.system(size: 26))
                            .foregroundColor(liked.contains(track.id) ? .pink : .white)
                    }
                }
                .padding(.horizontal, 28)

                VStack(spacing: 4) {
                    Slider(value: $position, in: 0...track.duration)
                        .tint(.white)
                    HStack {
                        Text(format(position))
                        Spacer()
                        Text("-\(format(track.duration - position))")
                    }
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                }
                .padding(.horizontal, 28)

                HStack(spacing: 40) {
                    Button {
                        shuffle.toggle()
                    } label: {
                        Image(systemName: "shuffle")
                            .foregroundColor(shuffle ? .pink : .white.opacity(0.7))
                    }
                    Button {
                        previous()
                    } label: {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.white)
                    }
                    Button {
                        playing.toggle()
                    } label: {
                        Image(systemName: playing ? "pause.fill" : "play.fill")
                            .font(.system(size: 54))
                            .foregroundColor(.white)
                    }
                    Button {
                        next()
                    } label: {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.white)
                    }
                    Button {
                        repeatOne.toggle()
                    } label: {
                        Image(systemName: "repeat.1")
                            .foregroundColor(repeatOne ? .pink : .white.opacity(0.7))
                    }
                }
                .font(.system(size: 20))

                VStack(spacing: 0) {
                    ForEach(tracks) { item in
                        Button {
                            currentIndex = item.id
                            position = 0
                            playing = true
                        } label: {
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(LinearGradient(colors: item.colors, startPoint: .top, endPoint: .bottom))
                                    .frame(width: 42, height: 42)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title)
                                        .font(.headline)
                                        .foregroundColor(item.id == currentIndex ? .pink : .white)
                                    Text(item.artist)
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.65))
                                }
                                Spacer()
                                if item.id == currentIndex && playing {
                                    Image(systemName: "speaker.wave.2.fill")
                                        .foregroundColor(.pink)
                                }
                                Text(format(item.duration))
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.65))
                            }
                            .padding(.vertical, 7)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 28)
                Spacer().frame(height: 30)
            }
        }
        .onReceive(timer) { _ in
            guard playing else { return }
            position += 1
            if position >= track.duration {
                if repeatOne {
                    position = 0
                } else {
                    next()
                }
            }
        }
    }

    private func barHeight(_ i: Int) -> CGFloat {
        let heights: [CGFloat] = [16, 30, 22, 34, 18]
        let phase = Int(position) % 2 == 0
        return phase ? heights[i] : heights[(i + 2) % heights.count]
    }

    private func next() {
        if shuffle {
            currentIndex = Int.random(in: 0..<tracks.count)
        } else {
            currentIndex = (currentIndex + 1) % tracks.count
        }
        position = 0
    }

    private func previous() {
        if position > 3 {
            position = 0
        } else {
            currentIndex = (currentIndex - 1 + tracks.count) % tracks.count
            position = 0
        }
    }

    private func format(_ t: TimeInterval) -> String {
        String(format: "%d:%02d", Int(t) / 60, Int(t) % 60)
    }
}

// MARK: - 電話

struct PhoneCallView: View {
    @State private var number = ""
    @State private var calling = false
    @State private var callSeconds = 0
    @State private var muted = false
    @State private var speaker = false
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let keys = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "*", "0", "#"]

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            if calling {
                callScreen
            } else {
                keypad
            }
        }
        .onReceive(timer) { _ in
            if calling { callSeconds += 1 }
        }
    }

    private var keypad: some View {
        VStack(spacing: 18) {
            Spacer().frame(height: 70)
            Text(number.isEmpty ? "番号を入力" : number)
                .font(.system(size: 40, weight: .light))
                .foregroundColor(number.isEmpty ? .secondary : .primary)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(height: 52)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 24), count: 3), spacing: 16) {
                ForEach(keys, id: \.self) { key in
                    Button {
                        if number.count < 15 { number += key }
                    } label: {
                        VStack(spacing: 0) {
                            Text(key)
                                .font(.system(size: 32, weight: .medium))
                            Text(letters(for: key))
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.secondary)
                        }
                        .foregroundColor(.primary)
                        .frame(width: 78, height: 78)
                        .background(Color(.secondarySystemBackground), in: Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 44)
            HStack(spacing: 44) {
                Color.clear.frame(width: 78, height: 78)
                Button {
                    guard !number.isEmpty else { return }
                    calling = true
                    callSeconds = 0
                } label: {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                        .frame(width: 78, height: 78)
                        .background(number.isEmpty ? Color.gray : Color.green, in: Circle())
                }
                .buttonStyle(.plain)
                Button {
                    if !number.isEmpty { number.removeLast() }
                } label: {
                    Image(systemName: "delete.left")
                        .font(.system(size: 28))
                        .foregroundColor(.primary)
                        .frame(width: 78, height: 78)
                }
                .buttonStyle(.plain)
            }
            Spacer().frame(height: 36)
        }
    }

    private var callScreen: some View {
        ZStack {
            LinearGradient(colors: [.indigo, .purple, .pink], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 16) {
                Spacer().frame(height: 80)
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.25))
                        .frame(width: 110, height: 110)
                    Image(systemName: "person.fill")
                        .font(.system(size: 54))
                        .foregroundColor(.white)
                }
                Text(number)
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundColor(.white)
                Text(callSeconds < 3 ? "発信中..." : format(callSeconds))
                    .font(.headline)
                    .foregroundColor(.white.opacity(0.85))
                Spacer()
                HStack(spacing: 44) {
                    callToggle(symbol: muted ? "mic.slash.fill" : "mic.fill", label: "消音", on: muted) {
                        muted.toggle()
                    }
                    callToggle(symbol: "speaker.wave.3.fill", label: "スピーカー", on: speaker) {
                        speaker.toggle()
                    }
                }
                Button {
                    calling = false
                    muted = false
                    speaker = false
                } label: {
                    Image(systemName: "phone.down.fill")
                        .font(.system(size: 34))
                        .foregroundColor(.white)
                        .frame(width: 76, height: 76)
                        .background(Color.red, in: Circle())
                }
                .buttonStyle(.plain)
                .padding(.top, 28)
                .padding(.bottom, 54)
            }
        }
    }

    private func callToggle(symbol: String, label: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 7) {
                Image(systemName: symbol)
                    .font(.system(size: 26))
                    .foregroundColor(on ? .black : .white)
                    .frame(width: 68, height: 68)
                    .background(on ? Color.white : Color.white.opacity(0.28), in: Circle())
                Text(label)
                    .font(.caption)
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(.plain)
    }

    private func letters(for key: String) -> String {
        switch key {
        case "2": return "ABC"
        case "3": return "DEF"
        case "4": return "GHI"
        case "5": return "JKL"
        case "6": return "MNO"
        case "7": return "PQRS"
        case "8": return "TUV"
        case "9": return "WXYZ"
        case "0": return "+"
        default: return " "
        }
    }

    private func format(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

// MARK: - メッセージ

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let mine: Bool
}

struct MessagesView: View {
    @State private var messages: [ChatMessage] = [
        ChatMessage(text: "やっほー！シミュレーターできた？", mine: false),
        ChatMessage(text: "できたよ。ホーム画面も動く", mine: true),
        ChatMessage(text: "すごい！電卓も使えるの？", mine: false)
    ]
    @State private var draft = ""
    @State private var replyIndex = 0

    private let replies = [
        "いいね！",
        "それ面白そう",
        "あとで見せて",
        "了解！",
        "すごいじゃん"
    ]

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 0) {
                VStack(spacing: 4) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(colors: [.gray, .black], startPoint: .top, endPoint: .bottom))
                            .frame(width: 52, height: 52)
                        Image(systemName: "person.fill")
                            .foregroundColor(.white)
                            .font(.system(size: 26))
                    }
                    Text("友だち")
                        .font(.headline)
                }
                .padding(.top, 56)
                .padding(.bottom, 10)
                Divider()

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(messages) { message in
                                HStack {
                                    if message.mine { Spacer() }
                                    Text(message.text)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 10)
                                        .background(
                                            message.mine ? Color.blue : Color(.secondarySystemBackground),
                                            in: RoundedRectangle(cornerRadius: 20)
                                        )
                                        .foregroundColor(message.mine ? .white : .primary)
                                        .frame(maxWidth: 280, alignment: message.mine ? .trailing : .leading)
                                    if !message.mine { Spacer() }
                                }
                                .id(message.id)
                            }
                        }
                        .padding(16)
                    }
                    .onChange(of: messages.count) { _, _ in
                        if let last = messages.last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }

                HStack(spacing: 10) {
                    TextField("メッセージ", text: $draft)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color(.secondarySystemBackground), in: Capsule())
                    Button {
                        send()
                    } label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 34))
                            .foregroundColor(draft.isEmpty ? .gray : .blue)
                    }
                    .disabled(draft.isEmpty)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 40)
                .padding(.top, 8)
            }
        }
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        messages.append(ChatMessage(text: text, mine: true))
        draft = ""
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            messages.append(ChatMessage(text: replies[replyIndex % replies.count], mine: false))
            replyIndex += 1
        }
    }
}

// MARK: - ブラウザ

struct WebPage: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let colors: [Color]
    let headline: String
    let body: String
}

let webPages: [WebPage] = [
    WebPage(id: "start", title: "スタート", symbol: "house.fill", colors: [.blue, .cyan],
            headline: "お気に入り",
            body: "よく使うページをここから開けます。下のカードをタップしてみてください。"),
    WebPage(id: "news", title: "ニュース", symbol: "newspaper.fill", colors: [.red, .orange],
            headline: "今日の話題",
            body: "スマホの中でスマホが動く時代。ホーム画面の再現アプリが話題になっています。ロック画面からコントロールセンターまで、細部まで作り込まれています。"),
    WebPage(id: "recipe", title: "レシピ", symbol: "fork.knife", colors: [.green, .mint],
            headline: "簡単オムライス",
            body: "卵2個とごはん、ケチャップを用意します。チキンライスを炒めて、半熟の卵で包んだら完成です。"),
    WebPage(id: "travel", title: "旅行", symbol: "airplane", colors: [.purple, .pink],
            headline: "週末の小旅行",
            body: "電車で1時間の温泉街へ。露天風呂と地元のそばが楽しめる、のんびりした休日プランです。"),
    WebPage(id: "tech", title: "テック", symbol: "cpu.fill", colors: [.indigo, .blue],
            headline: "SwiftUI入門",
            body: "SwiftUIは宣言的にUIを書けるフレームワークです。状態が変わると画面が自動で更新されるのが特徴です。")
]

struct BrowserView: View {
    @State private var history: [String] = ["start"]
    @State private var historyIndex = 0
    @State private var address = "start.example"
    @State private var bookmarks: Set<String> = ["news"]

    private var page: WebPage {
        webPages.first { $0.id == history[historyIndex] } ?? webPages[0]
    }

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer().frame(height: 52)
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        ZStack {
                            LinearGradient(colors: page.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                            Image(systemName: page.symbol)
                                .font(.system(size: 80))
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .frame(height: 210)
                        .cornerRadius(20)

                        Text(page.headline)
                            .font(.system(size: 30, weight: .bold))
                        Text(page.body)
                            .font(.body)
                            .lineSpacing(6)
                            .foregroundColor(.secondary)

                        if page.id == "start" {
                            Text("お気に入り")
                                .font(.headline)
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 2), spacing: 14) {
                                ForEach(webPages.dropFirst()) { item in
                                    Button {
                                        navigate(to: item.id)
                                    } label: {
                                        VStack(spacing: 10) {
                                            Image(systemName: item.symbol)
                                                .font(.system(size: 34))
                                                .foregroundColor(.white)
                                                .frame(width: 64, height: 64)
                                                .background(
                                                    LinearGradient(colors: item.colors, startPoint: .top, endPoint: .bottom),
                                                    in: RoundedRectangle(cornerRadius: 16)
                                                )
                                            Text(item.title)
                                                .font(.headline)
                                                .foregroundColor(.primary)
                                        }
                                        .padding(16)
                                        .frame(maxWidth: .infinity)
                                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(20)
                }

                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        Image(systemName: "lock.fill")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        TextField("検索またはURL", text: $address)
                            .autocapitalization(.none)
                            .onSubmit { submitAddress() }
                        Button {
                            submitAddress()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(Color(.secondarySystemBackground), in: Capsule())

                    HStack(spacing: 44) {
                        Button {
                            if historyIndex > 0 {
                                historyIndex -= 1
                                address = "\(page.id).example"
                            }
                        } label: {
                            Image(systemName: "chevron.left")
                        }
                        .disabled(historyIndex == 0)
                        Button {
                            if historyIndex < history.count - 1 {
                                historyIndex += 1
                                address = "\(page.id).example"
                            }
                        } label: {
                            Image(systemName: "chevron.right")
                        }
                        .disabled(historyIndex >= history.count - 1)
                        Button {
                            navigate(to: "start")
                        } label: {
                            Image(systemName: "house")
                        }
                        Button {
                            if bookmarks.contains(page.id) {
                                bookmarks.remove(page.id)
                            } else {
                                bookmarks.insert(page.id)
                            }
                        } label: {
                            Image(systemName: bookmarks.contains(page.id) ? "bookmark.fill" : "bookmark")
                        }
                    }
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.blue)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 40)
            }
        }
    }

    private func navigate(to id: String) {
        if historyIndex < history.count - 1 {
            history = Array(history.prefix(historyIndex + 1))
        }
        history.append(id)
        historyIndex = history.count - 1
        address = "\(id).example"
    }

    private func submitAddress() {
        let query = address.lowercased()
        if let match = webPages.first(where: { query.contains($0.id) || query.contains($0.title) }) {
            navigate(to: match.id)
        } else {
            navigate(to: "start")
        }
    }
}
