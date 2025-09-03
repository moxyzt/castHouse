//
//  ContentDataManager.swift
//  castHouse
//
//  内容数据管理器：管理每日内容、节日和小组件数据
//

import Foundation

// 每日内容数据结构
struct DailyContent: Codable {
    let date: String        // 日期 "2025-09-03"
    let weekday: String     // 星期 "Wednesday"
    let holiday: String     // 节日名称（空字符串表示非节日）
    let copyZh: String      // 中文文案
    let copyEn: String      // 英文文案
    let artId: String       // 插画ID（用于选择显示哪个Modern Family角色）
    let type: String        // 类型：T1(普通日) 或 T2(节日)
    let layout: String      // 布局：default 或 holiday
}

// 内容数据管理器：负责生成每日小组件内容
class ContentDataManager: ObservableObject {
    // @Published 让SwiftUI界面能自动更新当这些值改变时
    @Published var todayContent: DailyContent?
    
    // 节日数据库（月-日：节日名称）
    private let holidays: [String: String] = [
        "01-01": "新年",
        "02-14": "情人节",
        "03-08": "妇女节",
        "05-01": "劳动节",
        "06-01": "儿童节",
        "10-01": "国庆节",
        "10-31": "万圣节",
        "12-25": "圣诞节"
    ]
    
    // Art ID映射（用于决定显示哪个Modern Family角色插画）
    private let artMapping: [Int: String] = [
        0: "claire_icon_001",   // 妈妈 Claire
        1: "phil_icon_001",     // 爸爸 Phil
        2: "haley_icon_001",    // 大女儿 Haley
        3: "alex_icon_001",     // 二女儿 Alex
        4: "luke_icon_001",     // 儿子 Luke
        5: "jay_icon_001",      //  Jay
        6: "gloria_icon_001"    //  Gloria
    ]
    
    // 初始化：自动生成今天的内容
    init() {
        generateTodayContent()
    }
    
    // 生成今天的内容数据（核心功能）
    func generateTodayContent() {
        let today = Date()
        let calendar = Calendar.current
        let formatter = DateFormatter()
        
        // 获取基本日期信息
        formatter.dateFormat = "yyyy-MM-dd"
        let dateString = formatter.string(from: today)
        
        formatter.dateFormat = "EEEE"
        formatter.locale = Locale(identifier: "zh_CN")
        let weekday = formatter.string(from: today)
        
        // 检查今天是否为节日
        formatter.dateFormat = "MM-dd"
        let monthDay = formatter.string(from: today)
        let holidayName = holidays[monthDay] ?? ""
        
        // 生成文案内容
        var copyZh = ""
        var copyEn = ""
        var contentType = "T1"  // 默认为普通日
        
        if !holidayName.isEmpty {
            // 节日内容
            copyZh = holidayName
            copyEn = getEnglishHolidayName(holidayName)
            contentType = "T2"
        } else {
            // 普通日内容（周五倒计时功能）
            let currentWeekday = calendar.component(.weekday, from: today)
            if currentWeekday == 6 { // 周五（周日=1, 周一=2, ..., 周五=6）
                copyZh = "今天就是周五！"
                copyEn = "It's Friday!"
            } else {
                let daysUntilFriday = calculateDaysUntilFriday(from: today)
                copyZh = "不是，还有\(daysUntilFriday)天"
                copyEn = "Not yet, \(daysUntilFriday) more days."
            }
        }
        
        // 根据日期生成Art ID（每天显示不同的角色）
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: today) ?? 1
        let artIndex = dayOfYear % artMapping.count
        let artId = artMapping[artIndex] ?? "claire_icon_001"
        
        // 创建今日内容对象
        todayContent = DailyContent(
            date: dateString,
            weekday: weekday,
            holiday: holidayName,
            copyZh: copyZh,
            copyEn: copyEn,
            artId: artId,
            type: contentType,
            layout: contentType == "T2" ? "holiday" : "default"
        )
    }
    
    // 计算距离下个周五的天数
    private func calculateDaysUntilFriday(from date: Date) -> Int {
        let calendar = Calendar.current
        let currentWeekday = calendar.component(.weekday, from: date)
        
        // 苹果日历系统：周日=1, 周一=2, ..., 周五=6, 周六=7
        let fridayWeekday = 6
        
        if currentWeekday < fridayWeekday {
            return fridayWeekday - currentWeekday
        } else if currentWeekday == fridayWeekday {
            return 0  // 今天就是周五
        } else {
            return 7 - currentWeekday + fridayWeekday  // 计算到下周五的天数
        }
    }
    
    // 获取节日的英文名称
    private func getEnglishHolidayName(_ chineseName: String) -> String {
        let mapping: [String: String] = [
            "新年": "New Year",
            "情人节": "Valentine's Day",
            "妇女节": "Women's Day",
            "劳动节": "Labor Day",
            "儿童节": "Children's Day",
            "国庆节": "National Day",
            "万圣节": "Halloween",
            "圣诞节": "Christmas"
        ]
        return mapping[chineseName] ?? chineseName
    }
}
