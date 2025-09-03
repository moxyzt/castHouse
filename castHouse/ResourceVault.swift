//
//  ResourceVault.swift
//  castHouse
//
//  资源库管理器：管理解锁的图标资源
//

import Foundation
import SwiftUI

// 应用图标数据结构
struct AppIcon {
    let name: String
    let assetName: String
}

// 资源库管理器：负责管理9个应用图标资源
class ResourceVault: ObservableObject {
    // @Published 让SwiftUI界面能自动更新当这些值改变时
    @Published var isResourcesUnlocked = false  // 资源是否已解锁
    @Published var availableIcons: [AppIcon] = [] // 可用的图标列表
    
    // 初始化：加载资源并检查解锁状态
    init() {
        loadResources()
        // 从本地存储检查资源解锁状态
        isResourcesUnlocked = UserDefaults.standard.bool(forKey: "ResourcesUnlocked")
    }
    
    // 加载可用的图标资源（9个应用图标）
    func loadResources() {
        availableIcons = [
            AppIcon(name: "支付宝", assetName: "alipay_icon"),
            AppIcon(name: "微信", assetName: "wechat_icon"),
            AppIcon(name: "电话", assetName: "phone_icon"),
            AppIcon(name: "相机", assetName: "camera_icon"),
            AppIcon(name: "小红书", assetName: "xiaohongshu_icon"),
            AppIcon(name: "备忘录", assetName: "notes_icon"),
            AppIcon(name: "多邻国", assetName: "duolingo_icon"),
            AppIcon(name: "星巴克", assetName: "starbucks_icon"),
            AppIcon(name: "音乐", assetName: "music_icon")
        ]
    }
    
    // 解锁资源（当用户测验≥90分或购买成功时调用）
    func unlockResources() {
        isResourcesUnlocked = true
        // 保存解锁状态到本地存储，这样用户重启应用后仍然解锁
        UserDefaults.standard.set(true, forKey: "ResourcesUnlocked")
    }
    
    // 重置资源锁定状态（用于测试，实际应用中可能不需要）
    func lockResources() {
        isResourcesUnlocked = false
        UserDefaults.standard.set(false, forKey: "ResourcesUnlocked")
    }
}
