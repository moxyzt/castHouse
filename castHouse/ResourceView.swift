//
//  ResourceView.swift
//  castHouse
//
//  资源展示界面：显示已解锁的图标资源（支持点击保存到相册）
//

import SwiftUI
import Photos

struct ResourceView: View {
    @ObservedObject var resourceVault: ResourceVault
    @Environment(\.presentationMode) var presentationMode

    // 轻提示
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""

    var body: some View {
        NavigationView {
            VStack {
                if resourceVault.isResourcesUnlocked {
                    // 显示解锁的资源
                    ScrollView {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 20) {
                            ForEach(resourceVault.availableIcons, id: \.assetName) { icon in
                                VStack {
                                    // 图标显示（来自 Assets）— 点击保存到相册
                                    Image(icon.assetName)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 60, height: 60)
                                        .cornerRadius(12)
                                        .onTapGesture {
                                            saveToPhotos(named: icon.assetName)
                                        }

                                    // 图标名称
                                    Text(icon.name)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                        .padding()
                    }

                    // 使用说明
                    VStack(spacing: 10) {
                        Text("🎉 资源已解锁！")
                            .font(.headline)
                            .foregroundColor(.green)

                        Text("点按图标可保存到相册，用于自定义你的应用外观")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(10)
                    .padding(.horizontal)

                } else {
                    // 未解锁状态
                    VStack(spacing: 20) {
                        // 锁定图标
                        Image(systemName: "lock.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)

                        Text("资源未解锁")
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text("完成Modern Family测验(≥90分)或购买资源包($0.99)来解锁9个应用图标")
                            .font(.body)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        // 预览部分解锁的图标（模糊效果）
                        VStack(spacing: 15) {
                            Text("预览图标资源：")
                                .font(.headline)
                                .foregroundColor(.primary)

                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 15) {
                                ForEach(resourceVault.availableIcons.prefix(6), id: \.assetName) { icon in
                                    VStack {
                                        Image(icon.assetName)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 50, height: 50)
                                            .cornerRadius(10)
                                            .opacity(0.65)     // 轻度透明表示未解锁
                                            .blur(radius: 1.5)  // 轻度模糊

                                        Text(icon.name)
                                            .font(.caption2)
                                            .foregroundColor(.gray)
                                            .blur(radius: 0.7)
                                    }
                                }
                            }
                        }
                        .padding()
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(15)
                        .padding(.horizontal)
                    }
                    .padding()
                }

                Spacer()
            }
            .navigationTitle("我的资源")
            .navigationBarItems(
                trailing: Button("完成") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            // 轻提示
            .alert(alertMessage, isPresented: $showAlert) {
                Button("好的", role: .cancel) { }
            }
        }
    }
}

// MARK: - 保存到相册
extension ResourceView {
    private func saveToPhotos(named assetName: String) {
        guard let image = UIImage(named: assetName) else {
            alertMessage = "未找到图片资源"
            showAlert = true
            return
        }

        // 仅添加照片权限
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            DispatchQueue.main.async {
                guard status == .authorized || status == .limited else {
                    alertMessage = "没有相册写入权限"
                    showAlert = true
                    return
                }
                UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
                alertMessage = "已保存到相册"
                showAlert = true
            }
        }
    }
}
