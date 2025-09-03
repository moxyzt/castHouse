//
//  QuizView.swift
//  castHouse
//
//  测验界面：显示问题、选项和处理用户交互
//

import SwiftUI

// 主测验界面
struct QuizView: View {
    @ObservedObject var quizEngine: QuizEngine
    @ObservedObject var iapManager: IAPManager
    @ObservedObject var resourceVault: ResourceVault
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if !quizEngine.isQuizCompleted {
                    // 显示当前题目
                    VStack(spacing: 20) {
                        // 进度指示器
                        ProgressView(
                            value: Double(quizEngine.currentQuestionIndex + 1),
                            total: Double(quizEngine.questions.count)
                        )
                        .padding()
                        
                        Text("问题 \(quizEngine.currentQuestionIndex + 1) / \(quizEngine.questions.count)")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        // 当前问题
                        Text(quizEngine.questions[quizEngine.currentQuestionIndex].question)
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .padding()
                        
                        // 选项列表
                        LazyVStack(spacing: 15) {
                            ForEach(0..<quizEngine.questions[quizEngine.currentQuestionIndex].options.count, id: \.self) { optionIndex in
                                Button(action: {
                                    quizEngine.submitAnswer(optionIndex)
                                    // 延迟0.5秒后自动进入下一题
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                        quizEngine.nextQuestion()
                                    }
                                }) {
                                    HStack {
                                        Text(quizEngine.questions[quizEngine.currentQuestionIndex].options[optionIndex])
                                            .foregroundColor(.black)
                                        Spacer()
                                    }
                                    .padding()
                                    .background(
                                        quizEngine.selectedAnswers[quizEngine.currentQuestionIndex] == optionIndex ?
                                        Color.blue.opacity(0.3) : Color.gray.opacity(0.1)
                                    )
                                    .cornerRadius(10)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                } else {
                    // 显示测验结果
                    QuizResultView(
                        score: quizEngine.finalScore,
                        iapManager: iapManager,
                        resourceVault: resourceVault,
                        onDismiss: {
                            presentationMode.wrappedValue.dismiss()
                        }
                    )
                }
                
                Spacer()
            }
            .navigationTitle("Modern Family 测验")
            .navigationBarItems(
                leading: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
        .onAppear {
            quizEngine.resetQuiz()  // 每次打开测验时重置状态
        }
    }
}

// 测验结果界面
struct QuizResultView: View {
    let score: Int
    @ObservedObject var iapManager: IAPManager
    @ObservedObject var resourceVault: ResourceVault
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 30) {
            // 分数显示
            VStack(spacing: 10) {
                Text("测验完成！")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                // 大分数显示
                Text("\(score) 分")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(score >= 90 ? .green : .orange)
                
                Text(score >= 90 ? "恭喜通过！" : "继续努力！")
                    .font(.title2)
                    .foregroundColor(.gray)
            }
            
            // 解锁选项
            VStack(spacing: 20) {
                if score >= 90 {
                    // 免费解锁（90分及以上）
                    Button(action: {
                        resourceVault.unlockResources()
                        onDismiss()
                    }) {
                        HStack {
                            Image(systemName: "gift.fill")
                            Text("免费解锁资源包")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                    }
                } else {
                    // 付费解锁选项（90分以下）
                    VStack(spacing: 15) {
                        // 重新测验按钮
                        Button(action: {
                            onDismiss()  // 关闭结果页面，回到主界面重新测验
                        }) {
                            HStack {
                                Image(systemName: "arrow.clockwise")
                                Text("重新测验")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(15)
                        }
                        
                        // $0.99内购解锁按钮
                        Button(action: {
                            iapManager.purchaseResourcePack { success in
                                if success {
                                    resourceVault.unlockResources()
                                    onDismiss()
                                }
                            }
                        }) {
                            HStack {
                                Image(systemName: "creditcard.fill")
                                Text(iapManager.purchaseInProgress ? "购买中..." : "$0.99 解锁资源包")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(iapManager.purchaseInProgress ? Color.gray : Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(15)
                        }
                        .disabled(iapManager.purchaseInProgress)  // 购买中时禁用按钮
                    }
                }
            }
            .padding(.horizontal, 30)
            
            Spacer()
        }
        .padding()
    }
}
