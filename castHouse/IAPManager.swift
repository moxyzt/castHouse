//
//  IAPManager.swift
//  castHouse
//
//  内购管理器：处理应用内购买逻辑
//

import Foundation
import StoreKit

// 内购管理器类：负责处理$0.99的资源包购买
class IAPManager: NSObject, ObservableObject {
    // @Published 让SwiftUI界面能自动更新当这些值改变时
    @Published var canMakePayments = false      // 设备是否支持内购
    @Published var purchaseInProgress = false   // 购买是否正在进行中
    
    // 产品标识符（需要在App Store Connect中配置）
    private let resourcePackProductID = "com.casthouse.resourcepack"
    
    // 初始化：设置支付队列监听
    override init() {
        super.init()
        // 检查设备是否支持内购
        canMakePayments = SKPaymentQueue.canMakePayments()
        // 添加支付队列观察者
        SKPaymentQueue.default().add(self)
    }
    
    // 析构：移除支付队列观察者
    deinit {
        SKPaymentQueue.default().remove(self)
    }
    
    // 购买资源包（当用户测验分数<90分时调用）
    func purchaseResourcePack(completion: @escaping (Bool) -> Void) {
        // 检查设备是否支持支付
        guard canMakePayments else {
            completion(false)
            return
        }
        
        // 在实际应用中，这里应该连接到真实的App Store
        // 为了演示，我们模拟一个成功的购买过程
        purchaseInProgress = true
        
        // 模拟2秒的购买过程
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.purchaseInProgress = false
            completion(true) // 模拟成功购买
        }
    }
    
    // 恢复购买（用户之前购买过但需要重新下载）
    func restorePurchases() {
        SKPaymentQueue.default().restoreCompletedTransactions()
    }
}

// MARK: - StoreKit代理方法
// 扩展IAPManager以实现StoreKit的代理协议
extension IAPManager: SKPaymentTransactionObserver {
    // 支付队列状态更新时调用
    func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) {
        for transaction in transactions {
            switch transaction.transactionState {
            case .purchased:
                // 购买成功处理
                completeTransaction(transaction)
            case .failed:
                // 购买失败处理
                failedTransaction(transaction)
            case .restored:
                // 恢复购买处理
                completeTransaction(transaction)
            case .deferred, .purchasing:
                // 购买进行中或延迟处理
                break
            @unknown default:
                break
            }
        }
    }
    
    // 完成交易处理
    private func completeTransaction(_ transaction: SKPaymentTransaction) {
        // 验证购买并解锁内容
        SKPaymentQueue.default().finishTransaction(transaction)
        purchaseInProgress = false
    }
    
    // 失败交易处理
    private func failedTransaction(_ transaction: SKPaymentTransaction) {
        // 处理购买失败
        SKPaymentQueue.default().finishTransaction(transaction)
        purchaseInProgress = false
    }
}
