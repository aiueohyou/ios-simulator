import SwiftUI

// MARK: - 写真

struct PhotoItem: Identifiable {
    let id: Int
    let title: String
    let colors: [Color]
    let symbol: String
}

let basePhotos: [PhotoItem] = [
    PhotoItem(id: 0, title: "富士山の朝", colors: [.indigo, .orange, .pink], symbol: "mountain.2.fill"),
    PhotoItem(id: 1, title: "海辺", colors: [.cyan, .blue, .teal], symbol: "water.waves"),
    PhotoItem(id: 2, title: "森の小道", colors: [.green, .mint, .yellow], symbol: "tree.fill"),
    PhotoItem(id: 3, title: "星空", colors: [.black, .indigo, .purple], symbol: "sparkles"),
    PhotoItem(id: 4, title: "桜並木", colors: [.pink, .red.opacity(0.7), .orange], symbol: "leaf.fill"),
    PhotoItem(id: 5, title: "夕日の街", colors: [.purple, .pink, .orange], symbol: "building.2.fill"),
    PhotoItem(id: 6, title: "雪原", colors: [.white, .cyan.opacity(0.6), .blue.opacity(0.7)], symbol: "snowflake"),
    PhotoItem(id: 7, title: "砂丘", colors: [.orange, .yellow, .brown], symbol: "sun.max.fill"),
    PhotoItem(id: 8, title: "湖畔", colors: [.teal, .green, .cyan], symbol: "drop.fill"),
    PhotoItem(id: 9, title: "雲海", colors: [.blue, .purple, .pink], symbol: "cloud.fill"),
    PhotoItem(id: 10, title: "紅葉", colors: [.red, .orange, .yellow], symbol: "leaf.circle.fill"),
    PhotoItem(id: 11, title: "夜景", colors: [.black, .blue, .yellow], symbol: "moon.stars.fill")
]

struct PhotosView: View {
    @ObservedObject var phone: PhoneState
    @State private var selected: PhotoItem? = nil
    @State private var favorites: Set<Int> = []
    @State private var showFavoritesOnly = false

    private var allPhotos: [PhotoItem] {
        let captured = phone.capturedPhotoSeeds.enumerated().map { index, seed in
            PhotoItem(
                id: 1000 + index,
                title: "撮影した写真 \(index + 1)",
                colors: wallpapers[seed % wallpapers.count].colors,
                symbol: "camera.fill"
            )
        }
        return captured + basePhotos
    }

    private var shown: [PhotoItem] {
        showFavoritesOnly ? allPhotos.filter { favorites.contains($0.id) } : allPhotos
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text("写真")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button(showFavoritesOnly ? "すべて" : "お気に入り") {
                        showFavoritesOnly.toggle()
                    }
                    .foregroundColor(.yellow)
                }
                .padding(.horizontal, 20)
                .padding(.top, 58)
                .padding(.bottom, 10)

                if shown.isEmpty {
                    Spacer()
                    Image(systemName: "heart.slash")
                        .font(.system(size: 44))
                        .foregroundColor(.gray)
                    Text("お気に入りがありません")
                        .foregroundColor(.gray)
                        .padding(.top, 8)
                    Spacer()
                } else {
                    ScrollView {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: 3), spacing: 3) {
                            ForEach(shown) { photo in
                                Button {
                                    selected = photo
                                } label: {
                                    photoTile(photo)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                Spacer().frame(height: 24)
            }

            if let photo = selected {
                photoDetail(photo)
                    .transition(.opacity)
            }
        }
    }

    private func photoTile(_ photo: PhotoItem) -> some View {
        ZStack {
            LinearGradient(colors: photo.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            Image(systemName: photo.symbol)
                .font(.system(size: 34))
                .foregroundColor(.white.opacity(0.85))
            if favorites.contains(photo.id) {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Image(systemName: "heart.fill")
                            .foregroundColor(.red)
                            .padding(6)
                    }
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .clipped()
    }

    private func photoDetail(_ photo: PhotoItem) -> some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer().frame(height: 50)
                ZStack {
                    LinearGradient(colors: photo.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image(systemName: photo.symbol)
                        .font(.system(size: 110))
                        .foregroundColor(.white.opacity(0.9))
                }
                .frame(height: 420)
                .cornerRadius(18)
                .padding(.horizontal, 16)

                Text(photo.title)
                    .font(.title3.bold())
                    .foregroundColor(.white)

                HStack(spacing: 44) {
                    Button {
                        moveSelection(photo, by: -1)
                    } label: {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.white)
                    }
                    Button {
                        if favorites.contains(photo.id) {
                            favorites.remove(photo.id)
                        } else {
                            favorites.insert(photo.id)
                        }
                    } label: {
                        Image(systemName: favorites.contains(photo.id) ? "heart.fill" : "heart")
                            .font(.system(size: 32))
                            .foregroundColor(.red)
                    }
                    Button {
                        moveSelection(photo, by: 1)
                    } label: {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.white)
                    }
                }
                Button("閉じる") {
                    withAnimation { selected = nil }
                }
                .foregroundColor(.white)
                Spacer()
            }
        }
    }

    private func moveSelection(_ photo: PhotoItem, by delta: Int) {
        guard let index = shown.firstIndex(where: { $0.id == photo.id }) else { return }
        let next = (index + delta + shown.count) % shown.count
        selected = shown[next]
    }
}

// MARK: - 天気

struct CityWeather: Identifiable {
    let id = UUID()
    let city: String
    let condition: String
    let symbol: String
    let temp: Int
    let high: Int
    let low: Int
    let hourly: [(String, String, Int)]
    let weekly: [(String, String, Int, Int)]
    let humidity: Int
    let wind: Int
    let uv: String
}

let weatherData: [CityWeather] = [
    CityWeather(
        city: "東京", condition: "晴れ", symbol: "sun.max.fill", temp: 24, high: 27, low: 18,
        hourly: [("今", "sun.max.fill", 24), ("13時", "sun.max.fill", 26), ("14時", "sun.max.fill", 27), ("15時", "cloud.sun.fill", 26), ("16時", "cloud.sun.fill", 24), ("17時", "cloud.fill", 22), ("18時", "moon.fill", 20)],
        weekly: [("今日", "sun.max.fill", 18, 27), ("明日", "cloud.sun.fill", 17, 25), ("水曜", "cloud.rain.fill", 16, 21), ("木曜", "cloud.fill", 15, 22), ("金曜", "sun.max.fill", 16, 26), ("土曜", "sun.max.fill", 18, 28)],
        humidity: 48, wind: 3, uv: "強い"
    ),
    CityWeather(
        city: "大阪", condition: "曇り", symbol: "cloud.fill", temp: 23, high: 25, low: 19,
        hourly: [("今", "cloud.fill", 23), ("13時", "cloud.fill", 24), ("14時", "cloud.sun.fill", 25), ("15時", "cloud.sun.fill", 25), ("16時", "cloud.fill", 23), ("17時", "cloud.fill", 21), ("18時", "moon.fill", 20)],
        weekly: [("今日", "cloud.fill", 19, 25), ("明日", "sun.max.fill", 18, 27), ("水曜", "sun.max.fill", 17, 26), ("木曜", "cloud.rain.fill", 16, 20), ("金曜", "cloud.fill", 15, 22), ("土曜", "sun.max.fill", 17, 25)],
        humidity: 61, wind: 4, uv: "中程度"
    ),
    CityWeather(
        city: "札幌", condition: "小雨", symbol: "cloud.rain.fill", temp: 12, high: 14, low: 8,
        hourly: [("今", "cloud.rain.fill", 12), ("13時", "cloud.rain.fill", 13), ("14時", "cloud.fill", 14), ("15時", "cloud.fill", 13), ("16時", "cloud.sun.fill", 12), ("17時", "cloud.fill", 10), ("18時", "moon.fill", 9)],
        weekly: [("今日", "cloud.rain.fill", 8, 14), ("明日", "cloud.fill", 7, 15), ("水曜", "sun.max.fill", 6, 17), ("木曜", "sun.max.fill", 8, 18), ("金曜", "cloud.sun.fill", 9, 16), ("土曜", "cloud.rain.fill", 8, 13)],
        humidity: 78, wind: 6, uv: "弱い"
    ),
    CityWeather(
        city: "那覇", condition: "快晴", symbol: "sun.max.fill", temp: 29, high: 31, low: 25,
        hourly: [("今", "sun.max.fill", 29), ("13時", "sun.max.fill", 30), ("14時", "sun.max.fill", 31), ("15時", "sun.max.fill", 30), ("16時", "cloud.sun.fill", 29), ("17時", "cloud.sun.fill", 28), ("18時", "moon.fill", 26)],
        weekly: [("今日", "sun.max.fill", 25, 31), ("明日", "sun.max.fill", 25, 30), ("水曜", "cloud.sun.fill", 24, 29), ("木曜", "cloud.sun.fill", 24, 29), ("金曜", "sun.max.fill", 25, 31), ("土曜", "sun.max.fill", 26, 32)],
        humidity: 70, wind: 5, uv: "非常に強い"
    )
]

struct WeatherView: View {
    @State private var selectedIndex = 0

    private var city: CityWeather { weatherData[selectedIndex] }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.1, green: 0.35, blue: 0.85), Color(red: 0.35, green: 0.7, blue: 1.0)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            ScrollView {
                VStack(spacing: 18) {
                    Spacer().frame(height: 52)
                    Picker("", selection: $selectedIndex) {
                        ForEach(weatherData.indices, id: \.self) { i in
                            Text(weatherData[i].city).tag(i)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 20)

                    VStack(spacing: 2) {
                        Text(city.city)
                            .font(.system(size: 36, weight: .medium))
                        Text("\(city.temp)°")
                            .font(.system(size: 96, weight: .thin))
                        HStack(spacing: 8) {
                            Image(systemName: city.symbol)
                            Text(city.condition)
                        }
                        .font(.title3)
                        Text("最高 \(city.high)°  最低 \(city.low)°")
                            .font(.headline)
                    }
                    .foregroundColor(.white)

                    card {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("時間ごとの予報")
                                .font(.caption.bold())
                                .foregroundColor(.white.opacity(0.8))
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 26) {
                                    ForEach(Array(city.hourly.enumerated()), id: \.offset) { _, item in
                                        VStack(spacing: 8) {
                                            Text(item.0).font(.subheadline.bold())
                                            Image(systemName: item.1)
                                                .foregroundColor(.yellow)
                                            Text("\(item.2)°").font(.headline)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    card {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("週間予報")
                                .font(.caption.bold())
                                .foregroundColor(.white.opacity(0.8))
                            ForEach(Array(city.weekly.enumerated()), id: \.offset) { _, day in
                                HStack {
                                    Text(day.0)
                                        .frame(width: 56, alignment: .leading)
                                    Image(systemName: day.1)
                                        .foregroundColor(.yellow)
                                        .frame(width: 30)
                                    Spacer()
                                    Text("\(day.2)°")
                                        .foregroundColor(.white.opacity(0.75))
                                    temperatureBar(low: day.2, high: day.3)
                                    Text("\(day.3)°")
                                }
                                .font(.headline)
                            }
                        }
                    }

                    HStack(spacing: 14) {
                        detailCard(title: "湿度", symbol: "humidity.fill", value: "\(city.humidity)%")
                        detailCard(title: "風速", symbol: "wind", value: "\(city.wind) m/s")
                        detailCard(title: "UV指数", symbol: "sun.max.trianglebadge.exclamationmark", value: city.uv)
                    }
                    .padding(.horizontal, 20)

                    Spacer().frame(height: 36)
                }
            }
        }
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .foregroundColor(.white)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 20)
    }

    private func detailCard(title: String, symbol: String, value: String) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: symbol)
                Text(title)
            }
            .font(.caption.bold())
            .foregroundColor(.white.opacity(0.8))
            Text(value)
                .font(.title3.bold())
        }
        .foregroundColor(.white)
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 20))
    }

    private func temperatureBar(low: Int, high: Int) -> some View {
        ZStack(alignment: .leading) {
            Capsule().fill(Color.white.opacity(0.25)).frame(width: 90, height: 5)
            Capsule()
                .fill(LinearGradient(colors: [.cyan, .yellow, .orange], startPoint: .leading, endPoint: .trailing))
                .frame(width: CGFloat(max(12, (high - low) * 7)), height: 5)
                .offset(x: CGFloat(max(0, (low - 5) * 2)))
        }
        .frame(width: 90)
    }
}

// MARK: - カメラ風

struct CameraView: View {
    @ObservedObject var phone: PhoneState
    @State private var mode = "写真"
    @State private var zoom: CGFloat = 1.0
    @State private var showGrid = true
    @State private var flashOn = false
    @State private var flashEffect = false
    @State private var sceneIndex = 0
    @State private var lastShotSeed: Int? = nil

    private let modes = ["スロー", "ビデオ", "写真", "ポートレート", "パノラマ"]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer().frame(height: 54)
                HStack(spacing: 26) {
                    Button {
                        flashOn.toggle()
                    } label: {
                        Image(systemName: flashOn ? "bolt.fill" : "bolt.slash.fill")
                            .foregroundColor(flashOn ? .yellow : .white)
                    }
                    Button {
                        showGrid.toggle()
                    } label: {
                        Image(systemName: showGrid ? "grid" : "square.dashed")
                            .foregroundColor(.white)
                    }
                    Button {
                        withAnimation { sceneIndex = (sceneIndex + 1) % wallpapers.count }
                    } label: {
                        Image(systemName: "arrow.triangle.2.circlepath.camera")
                            .foregroundColor(.white)
                    }
                }
                .font(.system(size: 20))
                .padding(.bottom, 12)

                preview
                    .padding(.horizontal, 4)

                HStack(spacing: 18) {
                    ForEach([0.5, 1.0, 2.0, 5.0], id: \.self) { z in
                        Button {
                            withAnimation { zoom = CGFloat(z) }
                        } label: {
                            Text(z == 0.5 ? ".5" : "\(Int(z))")
                                .font(.caption.bold())
                                .foregroundColor(zoom == CGFloat(z) ? .yellow : .white)
                                .frame(width: 38, height: 38)
                                .background(Color.white.opacity(0.18), in: Circle())
                        }
                    }
                }
                .padding(.vertical, 14)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 22) {
                        ForEach(modes, id: \.self) { m in
                            Button(m) {
                                mode = m
                            }
                            .font(.subheadline.bold())
                            .foregroundColor(mode == m ? .yellow : .white.opacity(0.75))
                        }
                    }
                    .padding(.horizontal, 40)
                }
                .padding(.bottom, 16)

                HStack {
                    thumbnail
                    Spacer()
                    shutterButton
                    Spacer()
                    Button {
                        withAnimation { sceneIndex = (sceneIndex + 1) % wallpapers.count }
                    } label: {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 26))
                            .foregroundColor(.white)
                            .frame(width: 52, height: 52)
                            .background(Color.white.opacity(0.18), in: Circle())
                    }
                }
                .padding(.horizontal, 36)
                .padding(.bottom, 42)
            }

            if flashEffect {
                Color.white.ignoresSafeArea()
                    .transition(.opacity)
            }
        }
    }

    private var preview: some View {
        ZStack {
            Group {
                LinearGradient(colors: wallpapers[sceneIndex].colors, startPoint: .top, endPoint: .bottom)
                Circle()
                    .fill(Color.yellow.opacity(0.9))
                    .frame(width: 90, height: 90)
                    .offset(x: 90, y: -170)
                    .blur(radius: 6)
                Ellipse()
                    .fill(Color.black.opacity(0.35))
                    .frame(width: 520, height: 220)
                    .offset(x: -120, y: 240)
                Ellipse()
                    .fill(Color.black.opacity(0.5))
                    .frame(width: 560, height: 240)
                    .offset(x: 150, y: 270)
                Image(systemName: "mountain.2.fill")
                    .font(.system(size: 120))
                    .foregroundColor(.white.opacity(0.35))
                    .offset(y: 60)
            }
            .scaleEffect(zoom)
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: zoom)
            if showGrid {
                gridOverlay
            }
            VStack {
                HStack {
                    Text(mode)
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.black.opacity(0.4), in: Capsule())
                    Spacer()
                    Text(String(format: "%.1fx", Double(zoom)))
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.black.opacity(0.4), in: Capsule())
                }
                .padding(12)
                Spacer()
            }
        }
        .frame(height: 470)
        .clipped()
        .scaleEffect(1.0)
    }

    private var gridOverlay: some View {
        GeometryReader { geo in
            Path { path in
                let w = geo.size.width
                let h = geo.size.height
                for i in 1...2 {
                    path.move(to: CGPoint(x: w * CGFloat(i) / 3, y: 0))
                    path.addLine(to: CGPoint(x: w * CGFloat(i) / 3, y: h))
                    path.move(to: CGPoint(x: 0, y: h * CGFloat(i) / 3))
                    path.addLine(to: CGPoint(x: w, y: h * CGFloat(i) / 3))
                }
            }
            .stroke(Color.white.opacity(0.45), lineWidth: 0.7)
        }
    }

    private var thumbnail: some View {
        Button {
            phone.launch(.photos)
        } label: {
            ZStack {
                if let seed = lastShotSeed {
                    LinearGradient(colors: wallpapers[seed % wallpapers.count].colors,
                                   startPoint: .top, endPoint: .bottom)
                } else {
                    Color.white.opacity(0.2)
                }
                Image(systemName: "photo.fill")
                    .foregroundColor(.white)
            }
            .frame(width: 52, height: 52)
            .cornerRadius(10)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white, lineWidth: 1.5))
        }
    }

    private var shutterButton: some View {
        Button {
            shoot()
        } label: {
            ZStack {
                Circle()
                    .stroke(Color.white, lineWidth: 5)
                    .frame(width: 76, height: 76)
                Circle()
                    .fill(mode == "ビデオ" ? Color.red : Color.white)
                    .frame(width: 62, height: 62)
            }
        }
        .buttonStyle(.plain)
    }

    private func shoot() {
        if flashOn {
            withAnimation(.easeOut(duration: 0.08)) { flashEffect = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                withAnimation(.easeIn(duration: 0.25)) { flashEffect = false }
            }
        }
        phone.capturedPhotoSeeds.append(sceneIndex)
        lastShotSeed = sceneIndex
        withAnimation { sceneIndex = (sceneIndex + 1) % wallpapers.count }
    }
}

// MARK: - カレンダー

struct CalendarView: View {
    @State private var monthOffset = 0
    @State private var selectedDay: Int? = nil
    @State private var events: [String: [String]] = [:]
    @State private var newEvent = ""

    private let calendar = Calendar(identifier: .gregorian)
    private let weekdays = ["日", "月", "火", "水", "木", "金", "土"]

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(monthTitle)
                            .font(.system(size: 30, weight: .bold))
                        Text("カレンダー")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button {
                        monthOffset -= 1
                        selectedDay = nil
                    } label: {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.red)
                    }
                    Button("今日") {
                        monthOffset = 0
                        selectedDay = calendar.component(.day, from: Date())
                    }
                    .foregroundColor(.red)
                    Button {
                        monthOffset += 1
                        selectedDay = nil
                    } label: {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.red)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 58)

                HStack(spacing: 0) {
                    ForEach(weekdays, id: \.self) { day in
                        Text(day)
                            .font(.caption.bold())
                            .foregroundColor(day == "日" ? .red : (day == "土" ? .blue : .secondary))
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 14)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 8) {
                    ForEach(Array(dayCells.enumerated()), id: \.offset) { _, day in
                        dayCell(day)
                    }
                }
                .padding(.horizontal, 14)

                Divider().padding(.horizontal, 20)

                if let day = selectedDay {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("\(monthTitle)\(day)日の予定")
                            .font(.headline)
                        let dayEvents = events[eventKey(day)] ?? []
                        if dayEvents.isEmpty {
                            Text("予定はありません")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(dayEvents, id: \.self) { event in
                                HStack(spacing: 10) {
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(Color.red)
                                        .frame(width: 5, height: 26)
                                    Text(event)
                                    Spacer()
                                    Button {
                                        events[eventKey(day)]?.removeAll { $0 == event }
                                    } label: {
                                        Image(systemName: "trash")
                                            .foregroundColor(.red)
                                    }
                                }
                            }
                        }
                        HStack(spacing: 10) {
                            TextField("予定を追加", text: $newEvent)
                                .textFieldStyle(.roundedBorder)
                            Button("追加") {
                                let trimmed = newEvent.trimmingCharacters(in: .whitespaces)
                                guard !trimmed.isEmpty else { return }
                                events[eventKey(day), default: []].append(trimmed)
                                newEvent = ""
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.red)
                        }
                    }
                    .padding(.horizontal, 20)
                } else {
                    Text("日付をタップすると予定を見られます")
                        .foregroundColor(.secondary)
                        .padding(.top, 6)
                }
                Spacer()
            }
        }
        .onAppear {
            if selectedDay == nil {
                selectedDay = calendar.component(.day, from: Date())
            }
        }
    }

    private var displayedMonth: Date {
        calendar.date(byAdding: .month, value: monthOffset, to: Date()) ?? Date()
    }

    private var monthTitle: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "yyyy年M月"
        return f.string(from: displayedMonth)
    }

    private var dayCells: [Int?] {
        let components = calendar.dateComponents([.year, .month], from: displayedMonth)
        guard let first = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: first) else {
            return []
        }
        let firstWeekday = calendar.component(.weekday, from: first) - 1
        var cells: [Int?] = Array(repeating: nil, count: firstWeekday)
        cells += range.map { Optional($0) }
        return cells
    }

    private func eventKey(_ day: Int) -> String {
        "\(monthTitle)-\(day)"
    }

    private func dayCell(_ day: Int?) -> some View {
        Group {
            if let day = day {
                Button {
                    selectedDay = day
                } label: {
                    VStack(spacing: 2) {
                        Text("\(day)")
                            .font(.system(size: 17, weight: isToday(day) ? .bold : .regular))
                            .foregroundColor(isToday(day) ? .white : .primary)
                            .frame(width: 40, height: 40)
                            .background(
                                Circle().fill(
                                    isToday(day) ? Color.red :
                                    (selectedDay == day ? Color.red.opacity(0.18) : Color.clear)
                                )
                            )
                        Circle()
                            .fill((events[eventKey(day)]?.isEmpty == false) ? Color.red : Color.clear)
                            .frame(width: 5, height: 5)
                    }
                }
                .buttonStyle(.plain)
            } else {
                Color.clear.frame(width: 40, height: 47)
            }
        }
    }

    private func isToday(_ day: Int) -> Bool {
        monthOffset == 0 && day == calendar.component(.day, from: Date())
    }
}

// MARK: - リマインダー

struct ReminderItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var done = false
}

struct RemindersView: View {
    @State private var items: [ReminderItem] = []
    @State private var newTitle = ""
    private let storageKey = "simulator.reminders.v1"

    var body: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()
            VStack(spacing: 0) {
                AppHeader(title: "リマインダー")
                HStack(spacing: 14) {
                    summaryCard(title: "今日", count: items.filter { !$0.done }.count, color: .blue, symbol: "calendar")
                    summaryCard(title: "完了", count: items.filter { $0.done }.count, color: .green, symbol: "checkmark.circle.fill")
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 14)

                List {
                    ForEach(items) { item in
                        HStack(spacing: 12) {
                            Button {
                                toggle(item)
                            } label: {
                                Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 24))
                                    .foregroundColor(item.done ? .orange : .secondary)
                            }
                            .buttonStyle(.plain)
                            Text(item.title)
                                .strikethrough(item.done)
                                .foregroundColor(item.done ? .secondary : .primary)
                        }
                    }
                    .onDelete { offsets in
                        items.remove(atOffsets: offsets)
                        save()
                    }
                }
                .listStyle(.plain)

                HStack(spacing: 10) {
                    TextField("新しいリマインダー", text: $newTitle)
                        .textFieldStyle(.roundedBorder)
                    Button {
                        add()
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.orange)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .onAppear { load() }
    }

    private func summaryCard(title: String, count: Int, color: Color, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    Circle().fill(color).frame(width: 34, height: 34)
                    Image(systemName: symbol)
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .bold))
                }
                Spacer()
                Text("\(count)")
                    .font(.system(size: 30, weight: .bold))
            }
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private func add() {
        let trimmed = newTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        items.append(ReminderItem(title: trimmed))
        newTitle = ""
        save()
    }

    private func toggle(_ item: ReminderItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].done.toggle()
            save()
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard items.isEmpty else { return }
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([ReminderItem].self, from: data) {
            items = decoded
        } else {
            items = [
                ReminderItem(title: "動画を投稿する"),
                ReminderItem(title: "サーバーのバックアップ"),
                ReminderItem(title: "部屋を片付ける", done: true)
            ]
        }
    }
}
