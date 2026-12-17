import AppKit
import EventKit
import Foundation

func printUsage() {
    print("""
    用法: export-reminders [YYYY-MM-DD]
    不传参数时默认导出当天完成的提醒事项，结果复制到剪贴板。
    """)
}

func parseDate(_ text: String) -> Date? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        .replacingOccurrences(of: "/", with: "-")
    let parts = trimmed.split(separator: "-", omittingEmptySubsequences: false)
    guard parts.count == 3,
          let year = Int(parts[0]),
          let month = Int(parts[1]),
          let day = Int(parts[2]),
          (1900...9999).contains(year),
          (1...12).contains(month),
          (1...31).contains(day)
    else {
        return nil
    }

    var components = DateComponents()
    components.calendar = Calendar.current
    components.timeZone = TimeZone.current
    components.year = year
    components.month = month
    components.day = day
    components.hour = 0
    components.minute = 0
    components.second = 0

    guard let date = components.date else { return nil }
    let check = Calendar.current.dateComponents([.year, .month, .day], from: date)
    guard check.year == year, check.month == month, check.day == day else {
        return nil
    }
    return date
}

func formatYMD(_ date: Date) -> String {
    let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
    return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
}

func formatHM(_ date: Date?) -> String {
    guard let date = date else { return "--:--" }
    let c = Calendar.current.dateComponents([.hour, .minute], from: date)
    return String(format: "%02d:%02d", c.hour ?? 0, c.minute ?? 0)
}

func formatIndentedNotes(_ notes: String) -> String {
    let normalized = notes
        .replacingOccurrences(of: "\r\n", with: "\n")
        .replacingOccurrences(of: "\r", with: "\n")
    return normalized
        .split(separator: "\n", omittingEmptySubsequences: false)
        .map { "  > \($0)" }
        .joined(separator: "\n")
}

func requestRemindersAccess(store: EKEventStore) -> (Bool, Error?) {
    let semaphore = DispatchSemaphore(value: 0)
    var granted = false
    var authError: Error?

    if #available(macOS 14.0, *) {
        store.requestFullAccessToReminders { ok, err in
            granted = ok
            authError = err
            semaphore.signal()
        }
    } else {
        store.requestAccess(to: .reminder) { ok, err in
            granted = ok
            authError = err
            semaphore.signal()
        }
    }

    semaphore.wait()
    return (granted, authError)
}

func run() -> Int32 {
    let args = Array(CommandLine.arguments.dropFirst())
    let now = Date()
    let todayStr = formatYMD(now)
    let targetDate: Date

    if let firstArg = args.first {
        if firstArg == "-h" || firstArg == "--help" {
            printUsage()
            return 0
        }
        if args.count > 1 {
            fputs("参数过多。用法: export-reminders [YYYY-MM-DD]\n", stderr)
            return 1
        }
        guard let parsed = parseDate(firstArg) else {
            fputs("无效日期格式: \(firstArg)（请使用 YYYY-MM-DD，例如 \(todayStr)）\n", stderr)
            return 1
        }
        targetDate = parsed
    } else {
        targetDate = now
    }

    let cal = Calendar.current
    let startDate = cal.startOfDay(for: targetDate)
    guard let endDate = cal.date(byAdding: .day, value: 1, to: startDate) else {
        fputs("计算日期范围失败。\n", stderr)
        return 1
    }
    let dateLabel = formatYMD(startDate)

    let store = EKEventStore()
    let (granted, authError) = requestRemindersAccess(store: store)
    guard granted else {
        let errDetail = authError.map { "（\($0.localizedDescription)）" } ?? ""
        fputs("没有访问「提醒事项」的权限\(errDetail)。请在「系统设置 → 隐私与安全性 → 提醒事项」中授权后重试。\n", stderr)
        return 1
    }

    let predicate = store.predicateForCompletedReminders(
        withCompletionDateStarting: startDate,
        ending: endDate,
        calendars: nil
    )

    let fetchSemaphore = DispatchSemaphore(value: 0)
    var fetched: [EKReminder] = []
    store.fetchReminders(matching: predicate) { reminders in
        fetched = reminders ?? []
        fetchSemaphore.signal()
    }
    fetchSemaphore.wait()

    let dayCompleted = fetched.filter { reminder in
        guard reminder.isCompleted, let compDate = reminder.completionDate else {
            return false
        }
        return compDate >= startDate && compDate < endDate
    }

    if dayCompleted.isEmpty {
        print("\(dateLabel) 没有找到已完成的提醒事项。")
        return 0
    }

    // 按列表分组，保持提醒事项 App 中的列表顺序
    var grouped: [String: [EKReminder]] = [:]
    for item in dayCompleted {
        let listId = item.calendar.calendarIdentifier
        grouped[listId, default: []].append(item)
    }

    let orderedCalendars = store.calendars(for: .reminder)
    var listBlocks: [String] = []
    var seenIds = Set<String>()

    func buildBlock(for calendar: EKCalendar, items: [EKReminder]) -> String {
        let sorted = items.sorted {
            ($0.completionDate ?? .distantPast) < ($1.completionDate ?? .distantPast)
        }
        var lines = ["## \(calendar.title)"]
        for item in sorted {
            let title = (item.title?.isEmpty == false) ? item.title! : "(无标题)"
            let timeStr = formatHM(item.completionDate)
            lines.append("- [x] \(title)（完成于 \(timeStr)）")
            if let notes = item.notes, !notes.isEmpty {
                lines.append(formatIndentedNotes(notes))
            }
        }
        lines.append("")
        return lines.joined(separator: "\n")
    }

    for calendar in orderedCalendars {
        let cid = calendar.calendarIdentifier
        if let items = grouped[cid], !items.isEmpty {
            seenIds.insert(cid)
            listBlocks.append(buildBlock(for: calendar, items: items))
        }
    }
    for (cid, items) in grouped where !seenIds.contains(cid) && !items.isEmpty {
        if let firstCal = items.first?.calendar {
            listBlocks.append(buildBlock(for: firstCal, items: items))
        }
    }

    let header = [
        "# 已完成提醒事项 (\(dateLabel))",
        "",
        "共完成 **\(dayCompleted.count)** 项：",
        "",
    ].joined(separator: "\n")

    let fullContent = header + "\n" + listBlocks.joined(separator: "\n")

    let pasteboard = NSPasteboard.general
    pasteboard.clearContents()
    guard pasteboard.setString(fullContent, forType: .string) else {
        fputs("写入系统剪贴板失败。\n", stderr)
        return 1
    }

    print("已将 \(dateLabel) 的 \(dayCompleted.count) 项已完成提醒事项复制到剪贴板。")
    return 0
}

exit(run())
