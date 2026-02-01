//
//  ChatView.swift
//  Xinsi
//
//  Created by Jeremy Shi on 2026/1/26.
//

import SwiftUI
import PhotosUI
import Combine

struct ChatView: View {
    let target: Target
    @StateObject private var viewModel: ChatViewModel
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    
    init(target: Target) {
        self.target = target
        _viewModel = StateObject(wrappedValue: ChatViewModel(target: target))
    }
    
    var body: some View {
        ZStack {
            // Background
            Color(hex: "0F0F11").ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Navigation Bar
                HStack {
                    // Back Button (Assuming NavigationLink wrapper)
                    // Usually implicit, but we can add target info
                    if let avatarUrl = target.avatarUrl, let url = URL(string: avatarUrl) {
                        AsyncImage(url: url) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            Circle().fill(Color.gray.opacity(0.3))
                        }
                        .frame(width: 40, height: 40)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Theme.Status.info, lineWidth: 2))
                    } else {
                        Circle()
                            .fill(Theme.Status.info)
                            .frame(width: 40, height: 40)
                            .overlay(Text(target.nickname.prefix(1)).foregroundColor(.white))
                    }
                    
                    VStack(alignment: .leading) {
                        Text(target.nickname)
                            .font(.headline)
                            .foregroundColor(.white)
                        Text(target.phaseDisplay)
                            .font(.caption)
                            .foregroundColor(Theme.Text.secondary)
                    }
                    
                    Spacer()
                }
                .padding()
                .background(Color.black.opacity(0.5))
                
                // Message List
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: viewModel.messages) { _ in
                        if let lastId = viewModel.messages.last?.id {
                            withAnimation {
                                proxy.scrollTo(lastId, anchor: .bottom)
                            }
                        }
                    }
                }
                
                // Input Bar
                HStack {
                    Spacer()
                    
                    // Image Picker - Main Action
                    PhotosPicker(
                        selection: $selectedItem,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        ZStack {
                            if viewModel.isUploading {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Image(systemName: "photo.circle.fill")
                                    .font(.system(size: 44))
                                    .foregroundColor(Theme.Status.info)
                                    .shadow(color: Theme.Status.info.opacity(0.5), radius: 10)
                            }
                        }
                    }
                    .onChange(of: selectedItem) { _, newItem in
                        guard let newItem = newItem else { return } // Ignore nil (reset) events
                        
                        Task {
                            if let data = try? await newItem.loadTransferable(type: Data.self) {
                                print("Image selected, size: \(data.count) bytes")
                                await viewModel.sendImage(data: data)
                                selectedItem = nil // Reset
                            } else {
                                print("Failed to load image data")
                            }
                        }
                    }
                    .disabled(viewModel.isUploading)
                    
                    Spacer()
                }
                .padding()
                .background(Color.black.opacity(0.8))
            }
        }
        .toolbar(.hidden, for: .tabBar) // Hide Bottom TabBar
    }
}

struct ChatImageView: View {
    let urlString: String
    @StateObject private var loader: ImageLoader
    
    init(urlString: String) {
        self.urlString = urlString
        _loader = StateObject(wrappedValue: ImageLoader(urlString: urlString))
    }
    
    var body: some View {
        Group {
            switch loader.state {
            case .loading:
                ProgressView()
                    .frame(width: 200, height: 200)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                    .onAppear { loader.load() }
            case .success(let image):
                image
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 200)
                    .cornerRadius(12)
            case .failure:
                VStack {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 30))
                        .foregroundColor(.red)
                    Text("加载失败")
                        .font(.caption)
                        .foregroundColor(.white)
                    Button("重试") {
                        loader.load()
                    }
                    .font(.caption)
                    .padding(.top, 4)
                }
                .frame(width: 200, height: 200)
                .background(Color.gray.opacity(0.3))
                .cornerRadius(12)
            }
        }
    }
}

class ImageLoader: ObservableObject {
    @Published var state: LoadingState = .loading
    private let urlString: String
    private var task: URLSessionDataTask?
    
    // Global Cache
    private static let cache = NSCache<NSString, UIImage>()
    
    enum LoadingState {
        case loading
        case success(Image)
        case failure
    }
    
    init(urlString: String) {
        self.urlString = urlString
    }
    
    func load() {
        guard let url = URL(string: urlString) ?? URL(string: urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "") else {
            self.state = .failure
            return
        }
        
        // 1. Check Cache
        if let cachedImage = Self.cache.object(forKey: url.absoluteString as NSString) {
            self.state = .success(Image(uiImage: cachedImage))
            return
        }
        
        // Prevent duplicate loads if already successful
        if case .success = state { return }
        
        state = .loading
        
        task?.cancel()
        task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            if let error = error {
                // Ignore cancellation errors (Code -999)
                if (error as NSError).code == -999 {
                    return
                }
                print("❌ Image Load Failed: \(url) - Error: \(error)")
                DispatchQueue.main.async {
                    self?.state = .failure
                }
                return
            }
            
            guard let data = data, let uiImage = UIImage(data: data) else {
                DispatchQueue.main.async {
                    self?.state = .failure
                }
                return
            }
            
            // 2. Save to Cache
            Self.cache.setObject(uiImage, forKey: url.absoluteString as NSString)
            
            let image = Image(uiImage: uiImage)
            DispatchQueue.main.async {
                self?.state = .success(image)
            }
        }
        task?.resume()
    }
    
    deinit {
        task?.cancel()
    }
}

// MARK: - Message Bubble
struct MessageBubble: View {
    let message: Message
    
    var isUser: Bool {
        message.role == "user"
    }
    
    // Determine if we should show the AI Analysis Card
    var showAnalysisCard: Bool {
        message.analysis != nil
    }
    
    // Dynamic Border Color based on Analysis Type
    var borderColor: Color {
        guard let type = message.analysis?.type else { return Theme.Status.info }
        
        if type.contains("废物") || type.contains("SHIT") {
            return .red
        } else if type.contains("兴趣") || type.contains("INTEREST") {
            return .green
        } else if type.contains("风险") || type.contains("RISK") {
            return .orange
        } else {
            return .gray
        }
    }
    
    var body: some View {
        HStack(alignment: .bottom) {
            if isUser { Spacer() }
            
            if showAnalysisCard {
                // AI Chain of Thought Card
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "brain.head.profile")
                            .foregroundColor(borderColor)
                        Text("AI 战术分析")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(borderColor)
                    }
                    
                    if let analysis = message.analysis {
                        Group {
                            if let type = analysis.type { 
                                Text("类型: \(type)")
                                    .font(.caption2)
                                    .foregroundColor(borderColor)
                            }
                            if let intent = analysis.intent { Text("意图: \(intent)").font(.caption2) }
                            if let strategy = analysis.strategy { Text("策略: \(strategy)").font(.caption2) }
                        }
                        .foregroundColor(Theme.Text.secondary)
                    }
                    
                    Divider().background(borderColor.opacity(0.5))
                    
                    Text(message.content)
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                }
                .padding()
                .background(Color.black.opacity(0.6))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(borderColor, lineWidth: 1)
                )
                .cornerRadius(12)
                .frame(maxWidth: 300)
                
            } else {
                // Normal User/Target Message
                VStack(alignment: isUser ? .trailing : .leading) {
                    if message.type == "image" {
                        ChatImageView(urlString: message.content)
                    } else {
                        Text(message.content)
                            .font(.system(size: 16))
                            .padding(12)
                            .background(isUser ? Theme.Status.info : Color(white: 0.2))
                            .foregroundColor(.white)
                            .cornerRadius(16)
                    }
                }
            }
            
            if !isUser { Spacer() }
        }
    }
}

// Helper for Hex Color
// Extension removed as it's already defined in Theme.swift
