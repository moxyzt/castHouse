//
//  ContentView.swift
//  castHouse
//
//  Cast House 主界面 - 修复版
//

import SwiftUI

struct ContentView: View {
    // 状态管理变量 - 用于控制应用的不同界面状态
    @StateObject private var quizEngine = QuizEngine()
    @StateObject private var iapManager = IAPManager()
    @StateObject private var resourceVault = ResourceVault()
    @State private var showQuiz = false
    @State private var showResources = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // 应用标题和logo区域
                VStack(spacing: 10) {
                    Image(systemName: "house.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                    Text("Cast House")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text("你的安全屋")
                        .font(.title3)
                        .foregroundColor(.gray)
                }
                .padding(.top, 40)
                
                Spacer()
                
                // 功能按钮区域
                VStack(spacing: 20) {
                    // 开始测验按钮
                    Button(action: {
                        showQuiz = true
                    }) {
                        HStack {
                            Image(systemName: "questionmark.circle.fill")
                            Text("开始 Modern Family 测验")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                    }
                    
                    // 我的资源按钮
                    Button(action: {
                        showResources = true
                    }) {
                        HStack {
                            Image(systemName: resourceVault.isResourcesUnlocked ? "folder.fill" : "lock.fill")
                            Text(resourceVault.isResourcesUnlocked ? "我的资源 (已解锁)" : "我的资源 (未解锁)")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(resourceVault.isResourcesUnlocked ? Color.green : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                    }
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                // 小组件预览区域
                VStack(spacing: 10) {
                    Text("今日小组件预览")
                        .font(.headline)
                    WidgetPreviewView()
                }
                .padding(.bottom, 40)
                
                // 状态信息
                if resourceVault.isResourcesUnlocked {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("资源包已解锁")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }
            .navigationTitle("Cast House")
            .navigationBarHidden(true)
        }
        // 弹出测验界面
        .sheet(isPresented: $showQuiz) {
            QuizView(quizEngine: quizEngine, iapManager: iapManager, resourceVault: resourceVault)
        }
        // 弹出资源管理界面
        .sheet(isPresented: $showResources) {
            ResourceView(resourceVault: resourceVault)
        }
    }
}

// 预览功能
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
