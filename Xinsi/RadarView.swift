import SwiftUI

struct RadarView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var showAddSheet = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 1. Top Custom Nav Bar
                    HStack {
                        Image(systemName: "hurricane") // Swirl Logo
                            .resizable()
                            .frame(width: 24, height: 24)
                            .foregroundColor(Theme.Status.info)
                        
                        VStack(alignment: .leading, spacing: 0) {
                            Text("XINSI")
                                .font(.system(size: 20, weight: .heavy))
                                .foregroundColor(.white)
                            Text("战术情感 CRM 系统 V2.0")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(Theme.Text.secondary)
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            showAddSheet = true
                        }) {
                            Image(systemName: "plus")
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Theme.Status.info)
                                .cornerRadius(8)
                        }
                        .padding(.leading, 12)
                        .sheet(isPresented: $showAddSheet) {
                            AddTargetView(onAddSuccess: {
                                Task {
                                    await viewModel.fetchTargets()
                                }
                            })
                        }
                    }
                    .padding()
                    
                    // 2. Filter Bar (Removed)
                    
                    // 3. Main List Area
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 16) {
                            ForEach(viewModel.targets) { target in
                                NavigationLink(destination: ChatView(target: target)) {
                                    TargetCardView(target: target)
                                        .padding(.horizontal)
                                }
                            }
                        }
                        .padding(.top, 16)
                        .padding(.bottom, 100) // Space for bottom tab bar
                    }
                }
                .navigationBarHidden(true)
            }
            .toolbar(.visible, for: .tabBar) // Ensure TabBar reappears
        }
    }
}
