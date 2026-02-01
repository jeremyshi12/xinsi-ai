//
//  SettingsView.swift
//  Xinsi
//
//  Created by Trae on 2026/01/30.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("userName") private var userName: String = "Operator"
    @AppStorage("userAvatar") private var userAvatar: String = "https://api.dicebear.com/7.x/bottts/png?seed=Operator"
    @AppStorage("isDarkMode") private var isDarkMode: Bool = true
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                if isDarkMode {
                    Color(hex: "0F0F11").ignoresSafeArea()
                } else {
                    Color(UIColor.systemGroupedBackground).ignoresSafeArea()
                }
                
                List {
                    // Section 0: Appearance
                    Section {
                        Toggle(isOn: $isDarkMode) {
                            HStack {
                                Image(systemName: isDarkMode ? "moon.fill" : "sun.max.fill")
                                    .foregroundColor(isDarkMode ? .purple : .orange)
                                Text("Dark Mode")
                                    .foregroundColor(.primary)
                            }
                        }
                    } header: {
                        Text("APPEARANCE")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.Status.info)
                    }
                    .listRowBackground(isDarkMode ? Color(hex: "1C1C1E") : Color(UIColor.secondarySystemGroupedBackground))
                    
                    // Section 1: Commander Info
                    Section {
                        HStack(spacing: 16) {
                            // Avatar
                            AsyncImage(url: URL(string: userAvatar)) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                Circle().fill(Color.gray.opacity(0.3))
                            }
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Theme.Status.info, lineWidth: 2))
                            .onTapGesture {
                                // Randomize avatar on tap
                                let seed = Int.random(in: 1...1000)
                                userAvatar = "https://api.dicebear.com/7.x/bottts/png?seed=\(seed)"
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("COMMANDER ID")
                                    .font(.caption)
                                    .foregroundColor(Theme.Text.secondary)
                                    .tracking(1)
                                
                                TextField("Enter Name", text: $userName)
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                            }
                        }
                        .padding(.vertical, 8)
                        .listRowBackground(isDarkMode ? Color(hex: "1C1C1E") : Color(UIColor.secondarySystemGroupedBackground))
                    } header: {
                        Text("COMMANDER")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.Status.info)
                    }
                    
                    // Section 2: System Status
                    Section {
                        StatusRow(label: "AI Brain", value: "Online", color: .green)
                        StatusRow(label: "Supabase", value: "Connected", color: .green)
                        StatusRow(label: "Tactics DB", value: "v2.0 (DeepSeek + Qwen)", color: Theme.Status.info)
                    } header: {
                        Text("SYSTEM STATUS")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.Status.info)
                    }
                    .listRowBackground(isDarkMode ? Color(hex: "1C1C1E") : Color(UIColor.secondarySystemGroupedBackground))
                    
                    // Section 3: About
                    Section {
                        HStack {
                            Text("Version")
                                .foregroundColor(.primary)
                            Spacer()
                            Text("XINSI v1.0")
                                .foregroundColor(Theme.Text.secondary)
                        }
                        
                        Button(action: {
                            // Mock Logout
                        }) {
                            Text("Log Out")
                                .foregroundColor(.red)
                                .fontWeight(.medium)
                        }
                    } header: {
                        Text("ABOUT")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(Theme.Status.info)
                    }
                    .listRowBackground(isDarkMode ? Color(hex: "1C1C1E") : Color(UIColor.secondarySystemGroupedBackground))
                }
                .listStyle(InsetGroupedListStyle())
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct StatusRow: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.primary)
            Spacer()
            Text(value)
                .foregroundColor(color)
                .fontWeight(.medium)
            if color == .green {
                Circle()
                    .fill(Color.green)
                    .frame(width: 6, height: 6)
            }
        }
    }
}
