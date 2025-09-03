//
//  WidgetProvider.swift
//  castHouse
//
//  小组件提供器：为iOS小组件提供内容和渲染
//

import SwiftUI

// 小组件预览视图（在主应用中显示小组件效果）
struct WidgetPreviewView: View {
    @StateObject private var contentManager = ContentDataManager()
    
    var body: some View {
        Group {
            if let content = contentManager.todayContent {
                WidgetContentView(content: content)
            } else {
                // 加载中状态
                Text("加载中...")
                    .foregroundColor(.gray)
            }
        }
        .frame(width: 300, height: 120)  // 小组件大小
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: .gray.opacity(0.3), radius: 5, x: 0, y: 2)
        .onAppear {
            contentManager.generateTodayContent()
        }
    }
}

// 小组件内容视图（实际的小组件界面）
struct WidgetContentView: View {
    let content: DailyContent
    
    var body: some View {
        HStack(spacing: 15) {
            // 左侧：角色插画区域
            VStack {
                // 显示Modern Family角色图标（现在用系统图标代替）
                Image(systemName: getSystemImageForArt(content.artId))
                    .font(.system(size: 40))
                    .foregroundColor(getColorForArt(content.artId))
                
                // 角色名称
                Text(getCharacterName(content.artId))
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            .frame(width: 80)
            
            // 右侧：文字信息区域
            VStack(alignment: .leading, spacing: 8) {
                // 日期和星期显示
                HStack {
                    Text(formatDate(content.date))
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Text(content.weekday)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                // 主要内容（节日或周五倒计时）
                if content.type == "T2" {
                    // 节日模式：显示节日名称
                    Text(content.copyZh)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                } else {
                    // 普通日模式：显示周五倒计时
                    Text(content.copyZh)
                        .font(.body)
                        .foregroundColor(.primary)
                }
                
                // 英文副标题
                Text(content.copyEn)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            
            Spacer()
        }
        .padding()
    }
    
    // 根据Art ID获取对应的系统图标
    private func getSystemImageForArt(_ artId: String) -> String {
        switch artId {
        case "claire_icon_001": return "person.fill"          // 妈妈 Claire
        case "phil_icon_001": return "eyeglasses"             // 爸爸 Phil (眼镜代表)
        case "haley_icon_001": return "heart.fill"            // 大女儿 Haley (爱心代表)
        case "alex_icon_001": return "book.fill"              // 二女儿 Alex (书本代表学霸)
        case "luke_icon_001": return "gamecontroller.fill"    // 儿子 Luke (游戏手柄代表)
        case "jay_icon_001": return "mustache.fill"           // 爷爷 Jay (胡须代表)
        case "gloria_icon_001": return "sun.max.fill"         // 奶奶 Gloria (太阳代表热情)
        default: return "house.fill"                          // 默认家庭图标
        }
    }
    
    // 根据Art ID获取对应的颜色
    private func getColorForArt(_ artId: String) -> Color {
        switch artId {
        case "claire_icon_001": return .blue      // 妈妈 - 蓝色
        case "phil_icon_001": return .brown       // 爸爸 - 棕色
        case "haley_icon_001": return .pink       // 大女儿 - 粉色
        case "alex_icon_001": return .green       // 二女儿 - 绿色
        case "luke_icon_001": return .orange      // 儿子 - 橙色
        case "jay_icon_001": return .gray         // 爷爷 - 灰色
        case "gloria_icon_001": return .yellow    // 奶奶 - 黄色
        default: return .blue                     // 默认蓝色
        }
    }
    
    // 根据Art ID获取角色名称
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
    
    // 格式化日期显示（将 2025-09-03 转换为 9月3日）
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
