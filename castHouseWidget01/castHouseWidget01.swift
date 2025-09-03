//
//  castHouseWidget01.swift
//  castHouseWidget01
//
//  Cast House 小组件 - 无Bundle声明版本
//

import WidgetKit
import SwiftUI

// 每日内容数据结构
struct DailyContent: Codable {
    let date: String
    let weekday: String
    let holiday: String
    let copyZh: String
    let copyEn: String
    let artId: String
    let type: String
    let layout: String
}

// 小组件数据提供器
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), content: createSampleContent())
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), content: generateTodayContent())
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let currentDate = Date()
        let content = generateTodayContent()
        let entry = SimpleEntry(date: currentDate, content: content)
        
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: currentDate)!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let content: DailyContent
}

struct castHouseWidget01EntryView: View {
    var entry: Provider.Entry

    var body: some View {
        HStack(spacing: 12) {
            VStack(spacing: 4) {
                Image(systemName: getSystemImageForArt(entry.content.artId))
                    .font(.system(size: 32))
                    .foregroundColor(getColorForArt(entry.content.artId))
                
                Text(getCharacterName(entry.content.artId))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(width: 60)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(formatDate(entry.content.date))
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    Text(entry.content.weekday)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                if entry.content.type == "T2" {
                    Text(entry.content.copyZh)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                } else {
                    Text(entry.content.copyZh)
                        .font(.callout)
                        .foregroundColor(.primary)
                }
                
                Text(entry.content.copyEn)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            
            Spacer()
        }
        .padding(12)
    }
    
    private func getSystemImageForArt(_ artId: String) -> String {
        switch artId {
        case "claire_icon_001": return "person.fill"
        case "phil_icon_001": return "eyeglasses"
        case "haley_icon_001": return "heart.fill"
        case "alex_icon_001": return "book.fill"
        case "luke_icon_001": return "gamecontroller.fill"
        case "jay_icon_001": return "mustache.fill"
        case "gloria_icon_001": return "sun.max.fill"
        default: return "house.fill"
        }
    }
    
    private func getColorForArt(_ artId: String) -> Color {
        switch artId {
        case "claire_icon_001": return .blue
        case "phil_icon_001": return .brown
        case "haley_icon_001": return .pink
        case "alex_icon_001": return .green
        case "luke_icon_001": return .orange
        case "jay_icon_001": return .gray
        case "gloria_icon_001": return .yellow
        default: return .blue
        }
    }
    
    private func getCharacterName(_ artId: String) -> String {
        switch artId {
        case "claire_icon_001": return "妈妈"
        case "phil_icon_001": return "爸爸"
        case "haley_icon_001": return "大女儿"
        case "alex_icon_001": return "二女儿"
        case "luke_icon_001": return "儿子"
        case "jay_icon_001": return "爷爷"
        case "gloria_icon_001": return "奶奶"
        default: return "家庭"
        }
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        if let date = formatter.date(from: dateString) {
            formatter.dateFormat = "M月d日"
            formatter.locale = Locale(identifier: "zh_CN")
            return formatter.string(from: date)
        }
        return dateString
    }
}

struct castHouseWidget01: Widget {
    let kind: String = "castHouseWidget01"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            castHouseWidget01EntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Cast House")
        .description("每日陪伴你的Modern Family角色，显示周五倒计时和节日提醒")
        .supportedFamilies([.systemMedium])
    }
}

// MARK: - 辅助函数

func createSampleContent() -> DailyContent {
    return DailyContent(
        date: "2025-09-03", weekday: "Wednesday", holiday: "",
        copyZh: "不是，还有2天", copyEn: "Not yet, 2 more days.",
        artId: "phil_icon_001", type: "T1", layout: "default"
    )
}

func generateTodayContent() -> DailyContent {
    let today = Date()
    let calendar = Calendar.current
    let formatter = DateFormatter()
    
    formatter.dateFormat = "yyyy-MM-dd"
    let dateString = formatter.string(from: today)
    
    formatter.dateFormat = "EEEE"
    formatter.locale = Locale(identifier: "zh_CN")
    let weekday = formatter.string(from: today)
    
    let holidays: [String: String] = [
        "01-01": "新年", "02-14": "情人节", "03-08": "妇女节",
        "05-01": "劳动节", "06-01": "儿童节", "10-01": "国庆节",
        "10-31": "万圣节", "12-25": "圣诞节"
    ]
    
    formatter.dateFormat = "MM-dd"
    let monthDay = formatter.string(from: today)
    let holidayName = holidays[monthDay] ?? ""
    
    var copyZh = ""
    var copyEn = ""
    var contentType = "T1"
    
    if !holidayName.isEmpty {
        copyZh = holidayName
        copyEn = getEnglishHolidayName(holidayName)
        contentType = "T2"
    } else {
        let currentWeekday = calendar.component(.weekday, from: today)
        if currentWeekday == 6 {
            copyZh = "今天就是周五！"
            copyEn = "It's Friday!"
        } else {
            let daysUntilFriday = calculateDaysUntilFriday(from: today)
            copyZh = "不是，还有\(daysUntilFriday)天"
            copyEn = "Not yet, \(daysUntilFriday) more days."
        }
    }
    
    let artMapping: [Int: String] = [
        0: "claire_icon_001", 1: "phil_icon_001", 2: "haley_icon_001",
        3: "alex_icon_001", 4: "luke_icon_001", 5: "jay_icon_001", 6: "gloria_icon_001"
    ]
    
    let dayOfYear = calendar.ordinality(of: .day, in: .year, for: today) ?? 1
    let artIndex = dayOfYear % artMapping.count
    let artId = artMapping[artIndex] ?? "claire_icon_001"
    
    return DailyContent(
        date: dateString, weekday: weekday, holiday: holidayName,
        copyZh: copyZh, copyEn: copyEn, artId: artId,
        type: contentType, layout: contentType == "T2" ? "holiday" : "default"
    )
}

func calculateDaysUntilFriday(from date: Date) -> Int {
    let calendar = Calendar.current
    let currentWeekday = calendar.component(.weekday, from: date)
    let fridayWeekday = 6
    
    if currentWeekday < fridayWeekday {
        return fridayWeekday - currentWeekday
    } else if currentWeekday == fridayWeekday {
        return 0
    } else {
        return 7 - currentWeekday + fridayWeekday
    }
}

func getEnglishHolidayName(_ chineseName: String) -> String {
    let mapping: [String: String] = [
        "新年": "New Year", "情人节": "Valentine's Day", "妇女节": "Women's Day",
        "劳动节": "Labor Day", "儿童节": "Children's Day", "国庆节": "National Day",
        "万圣节": "Halloween", "圣诞节": "Christmas"
    ]
    return mapping[chineseName] ?? chineseName
}
