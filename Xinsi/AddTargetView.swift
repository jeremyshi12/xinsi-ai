//
//  AddTargetView.swift
//  Xinsi
//
//  Created by Trae on 2026/01/30.
//

import SwiftUI

struct AddTargetView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var name: String = ""
    @State private var phase: String = "Talking" // Default to 'Talking' (接触)
    @State private var avatarUrl: String = ""
    @State private var isSubmitting: Bool = false
    @State private var errorMessage: String?
    
    var onAddSuccess: () -> Void
    
    let phases = [
        ("Talking", "阶段 1: 接触"),
        ("Crush", "阶段 2: 暧昧"),
        ("Dating", "阶段 3: 约会"),
        ("Cold", "冷淡期"),
        ("Lost", "断联")
    ]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("基本信息")) {
                    TextField("对方名字/备注", text: $name)
                    
                    Picker("当前阶段", selection: $phase) {
                        ForEach(phases, id: \.0) { phaseKey, phaseName in
                            Text(phaseName).tag(phaseKey)
                        }
                    }
                }
                
                Section(header: Text("外观 (可选)")) {
                    TextField("头像 URL (默认为随机)", text: $avatarUrl)
                    if !avatarUrl.isEmpty, let url = URL(string: avatarUrl) {
                        HStack {
                            Spacer()
                            AsyncImage(url: url) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                            Spacer()
                        }
                    }
                }
                
                if let errorMessage = errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("添加新目标")
            .navigationBarItems(
                leading: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button(action: submit) {
                    if isSubmitting {
                        ProgressView()
                    } else {
                        Text("确认添加")
                            .fontWeight(.bold)
                    }
                }
                .disabled(name.isEmpty || isSubmitting)
            )
        }
    }
    
    private func submit() {
        guard !name.isEmpty else { return }
        
        isSubmitting = true
        errorMessage = nil
        
        Task {
            do {
                // If avatar is empty, use DiceBear
                let finalAvatarUrl = avatarUrl.isEmpty 
                    ? "https://api.dicebear.com/7.x/avataaars/png?seed=\(name)" 
                    : avatarUrl
                
                try await SupabaseManager.shared.createTarget(
                    name: name,
                    status: phase,
                    avatarUrl: finalAvatarUrl
                )
                
                await MainActor.run {
                    onAddSuccess()
                    presentationMode.wrappedValue.dismiss()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "添加失败: \(error.localizedDescription)"
                    isSubmitting = false
                }
            }
        }
    }
}
