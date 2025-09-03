//
//  QuizEngine.swift
//  castHouse
//
//  测验引擎：管理测验题目、评分和结果处理
//

import Foundation
import SwiftUI

// 测验题目的数据结构
struct QuizQuestion {
    let question: String        // 问题文本
    let options: [String]      // 选项数组
    let correctAnswer: Int     // 正确答案的索引（0-3）
}

// 测验引擎类：负责管理整个测验流程
class QuizEngine: ObservableObject {
    // @Published 让SwiftUI界面能自动更新当这些值改变时
    @Published var questions: [QuizQuestion] = []           // 所有题目
    @Published var currentQuestionIndex = 0                 // 当前题目索引
    @Published var selectedAnswers: [Int] = []             // 用户选择的答案
    @Published var isQuizCompleted = false                 // 测验是否完成
    @Published var finalScore = 0                          // 最终分数
    
    // 初始化：创建QuizEngine时自动加载题目
    init() {
        loadQuestions()
    }
    
    // 加载测验题目数据（Modern Family主题）
    func loadQuestions() {
        questions = [
            QuizQuestion(
                question: "哪个角色经常说'我是最聪明的'这类话？",
                options: ["Phil", "Claire", "Jay", "Mitchell"],
                correctAnswer: 0
            ),
            QuizQuestion(
                question: "家庭聚餐时，谁通常负责准备食物？",
                options: ["Claire", "Jay", "Cameron", "Gloria"],
                correctAnswer: 0
            ),
            QuizQuestion(
                question: "哪个角色有最多搞笑的意外时刻？",
                options: ["Phil", "Luke", "Manny", "Haley"],
                correctAnswer: 0
            ),
            QuizQuestion(
                question: "谁经常关心家庭的日常安排？",
                options: ["Mitchell", "Cameron", "Claire", "Gloria"],
                correctAnswer: 2
            ),
            QuizQuestion(
                question: "哪个角色最像'完美主义者'？",
                options: ["Alex", "Claire", "Jay", "Mitchell"],
                correctAnswer: 1
            )
        ]
        
        // 初始化答案数组，-1表示未选择
        selectedAnswers = Array(repeating: -1, count: questions.count)
    }
    
    // 提交当前题目的答案
    func submitAnswer(_ answerIndex: Int) {
        if currentQuestionIndex < questions.count {
            selectedAnswers[currentQuestionIndex] = answerIndex
        }
    }
    
    // 移动到下一个问题
    func nextQuestion() {
        if currentQuestionIndex < questions.count - 1 {
            currentQuestionIndex += 1
        } else {
            completeQuiz()  // 如果是最后一题，完成测验
        }
    }
    
    // 完成测验并计算最终分数
    func completeQuiz() {
        var correctCount = 0
        
        // 遍历所有答案，计算正确答案数量
        for (index, selectedAnswer) in selectedAnswers.enumerated() {
            if selectedAnswer == questions[index].correctAnswer {
                correctCount += 1
            }
        }
        
        // 计算百分比分数
        finalScore = Int((Double(correctCount) / Double(questions.count)) * 100)
        isQuizCompleted = true
    }
    
    // 重置测验状态（用于重新开始测验）
    func resetQuiz() {
        currentQuestionIndex = 0
        selectedAnswers = Array(repeating: -1, count: questions.count)
        isQuizCompleted = false
        finalScore = 0
    }
}
