import Foundation

struct IPGeo: Decodable {
    let latitude: Double?
    let longitude: Double?
    let city: String?
    let region: String?
    let country_name: String?
    let timezone: String?
}

func intToChinese(_ n: Int) -> String {
    let digits = ["零","一","二","三","四","五","六","七","八","九"]
    if n == 0 { return digits[0] }
    if n < 0 { return "负" + intToChinese(-n) }

    var res = ""
    let hundred = n / 100
    let rest = n % 100

    if hundred > 0 {
        res += digits[hundred] + "百"
        if rest == 0 { return res }
        if rest < 10 {
            // e.g., 105 -> 一百零五
            return res + "零" + digits[rest]
        }
    }

    let ten = rest / 10
    let one = rest % 10

    if ten > 0 {
        if hundred == 0 && ten == 1 {
            // 10~19 -> 十一、十二...
            res += "十"
        } else if ten == 1 {
            // e.g., 110 -> 一百一十
            res += "一十"
        } else {
            res += digits[ten] + "十"
        }
    }
    if one > 0 { res += digits[one] }

    return res
}

struct DailyUnits: Decodable { }

struct Daily: Decodable {
    let time: [String]
    let weathercode: [Int]?
    let temperature_2m_max: [Double]?
    let temperature_2m_min: [Double]?
    let precipitation_probability_max: [Int]?
    let windspeed_10m_max: [Double]?
}

struct WeatherResponse: Decodable {
    let daily: Daily
}

// MARK: - Helpers

func syncFetch(url: URL, timeout: TimeInterval = 15) throws -> Data {
    var resultData: Data?
    var resultError: Error?
    let semaphore = DispatchSemaphore(value: 0)

    var request = URLRequest(url: url)
    request.timeoutInterval = timeout

    URLSession.shared.dataTask(with: request) { data, _, error in
        resultData = data
        resultError = error
        semaphore.signal()
    }.resume()

    _ = semaphore.wait(timeout: .now() + timeout)

    if let e = resultError { throw e }
    guard let d = resultData else {
        throw NSError(domain: "WeatherSpeaker", code: -1, userInfo: [NSLocalizedDescriptionKey: "No data"])
    }
    return d
}

func speak(_ text: String, voice: String? = nil, rateWPM: Int? = nil) {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/say")
    var args = [String]()
    if let voice = voice { args += ["-v", voice] }
    if let rate = rateWPM { args += ["-r", String(rate)] }
    args.append(text)
    process.arguments = args
    do {
        try process.run()
        process.waitUntilExit()
    } catch {
        // Fallback to printing if say fails
        FileHandle.standardOutput.write((text + "\n").data(using: .utf8)!)
    }
}

func weatherCodeToCN(_ code: Int) -> String {
    switch code {
    case 0: return "晴朗"
    case 1,2: return "多云"
    case 3: return "阴"
    case 45,48: return "有雾"
    case 51,53,55: return "毛毛雨"
    case 56,57: return "冻毛毛雨"
    case 61,63,65: return "小到大雨"
    case 66,67: return "冻雨"
    case 71,73,75: return "小到大雪"
    case 77: return "雪粒"
    case 80,81,82: return "阵雨"
    case 85,86: return "阵雪"
    case 95: return "雷阵雨"
    case 96,99: return "雷暴伴有冰雹"
    default: return "天气不明"
    }
}

func buildReport(dayLabel: String, index: Int, daily: Daily) -> String {
    let code = (daily.weathercode?[safe: index]).map(weatherCodeToCN) ?? "未知"
    let tmax = daily.temperature_2m_max?[safe: index].map { Int(round($0)) }
    let tmin = daily.temperature_2m_min?[safe: index].map { Int(round($0)) }
    let pop = daily.precipitation_probability_max?[safe: index]
    let wind = daily.windspeed_10m_max?[safe: index]

    var parts: [String] = []
    parts.append("\(dayLabel)天气：\(code)。")
    if let tmin = tmin, let tmax = tmax {
        parts.append("气温\(intToChinese(tmin))到\(intToChinese(tmax))度。")
    }
    if let pop = pop {
        if pop == 0 {
            parts.append("降雨率 零。")
        } else {
            parts.append("降雨率 \(intToChinese(pop))。")
        }
    }
    if let wind = wind {
        parts.append("最大风速\(intToChinese(Int(round(wind))))公里每小时。")
    }
    return parts.joined(separator: "")
}

extension Array {
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

// Enable/Disable flag helper
func disabledFlagURL() -> URL {
    let appSupport = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library")
        .appendingPathComponent("Application Support")
        .appendingPathComponent("WeatherSpeaker")
    return appSupport.appendingPathComponent(".disabled")
}

func ensureAppSupportDirExists() {
    let dir = disabledFlagURL().deletingLastPathComponent()
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
}

func isDisabled() -> Bool {
    return FileManager.default.fileExists(atPath: disabledFlagURL().path)
}

// Quiet hours helper: suppress speaking during 22:00–08:00 and 12:00–15:00 local time
func isQuietHours(now: Date = Date()) -> Bool {
    let calendar = Calendar.current
    let comps = calendar.dateComponents(in: TimeZone.current, from: now)
    guard let hour = comps.hour, let minute = comps.minute else { return false }
    let minutes = hour * 60 + minute
    // Night quiet hours: (22:00–24:00 and 00:00–08:00]
    if minutes >= 22 * 60 || minutes < 8 * 60 { return true }
    // Lunch break: (12:00–15:00]
    if minutes > 12 * 60 && minutes < 15 * 60 { return true }
    return false
}

// Only include tomorrow's weather after 18:01 local time
func shouldIncludeTomorrow(now: Date = Date()) -> Bool {
    let calendar = Calendar.current
    let comps = calendar.dateComponents(in: TimeZone.current, from: now)
    guard let hour = comps.hour, let minute = comps.minute else { return true }
    if hour < 18 { return false }
    if hour == 18 && minute < 1 { return false }
    return true
}

// MARK: - Main

do {
    // Ensure app support directory exists for logs/flags
    ensureAppSupportDirExists()

    // Global toggle: respect disabled flag
    if isDisabled() {
        let note = "WeatherSpeaker: 已被手动关闭（发现禁用标记），本次不播报。\n"
        FileHandle.standardOutput.write(note.data(using: .utf8)!)
        exit(0)
    }

    // Suppress during quiet hours
    if isQuietHours() {
        let note = "WeatherSpeaker: 处于免打扰时段（22:00–08:00 或 12:00–15:00），本次不播报。\n"
        FileHandle.standardOutput.write(note.data(using: .utf8)!)
        exit(0)
    }

    // 1) Temporarily hardcode location to Beijing, China
    let lat: Double = 39.9042
    let lon: Double = 116.4074

    // 2) Fetch weather from Open-Meteo
    var comps = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
    comps.queryItems = [
        URLQueryItem(name: "latitude", value: String(lat)),
        URLQueryItem(name: "longitude", value: String(lon)),
        URLQueryItem(name: "daily", value: "weathercode,temperature_2m_max,temperature_2m_min,precipitation_probability_max,windspeed_10m_max"),
        URLQueryItem(name: "timezone", value: "auto"),
        URLQueryItem(name: "forecast_days", value: "3")
    ]
    let weatherData = try syncFetch(url: comps.url!)
    let weather = try JSONDecoder().decode(WeatherResponse.self, from: weatherData)

    // Location greeting disabled and geolocation hardcoded to Beijing

    // 3) Compose speech
    let today = buildReport(dayLabel: "今天", index: 0, daily: weather.daily)
    let intro = ""
    var segments: [String] = [intro, today]
    if shouldIncludeTomorrow() {
        let tomorrow = buildReport(dayLabel: "明天", index: 1, daily: weather.daily)
        segments.append(tomorrow)
    }
    let message = segments.joined(separator: "")

    // 4) Speak (Mandarin Chinese voice: Ting-Ting)
    speak(message, voice: "Ting-Ting", rateWPM: 180)
} catch {
    let msg = "WeatherSpeaker 错误：\(error.localizedDescription)"
    FileHandle.standardError.write((msg + "\n").data(using: .utf8)!)
    // As a last resort, try to speak the error so user notices
    speak("天气播报遇到错误。", voice: "Ting-Ting", rateWPM: 180)
}
