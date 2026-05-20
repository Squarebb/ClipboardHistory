import Foundation

func formatClipboardDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    let calendar = Calendar.current

    if calendar.isDateInToday(date) {
        formatter.dateFormat = "HH:mm"
        return "今天 " + formatter.string(from: date)
    } else if calendar.isDateInYesterday(date) {
        formatter.dateFormat = "HH:mm"
        return "昨天 " + formatter.string(from: date)
    } else {
        formatter.dateFormat = "MM-dd HH:mm"
        return formatter.string(from: date)
    }
}
