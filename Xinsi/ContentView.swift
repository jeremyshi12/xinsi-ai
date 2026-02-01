import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct ContentView: View {
    @State private var selectedTab: Int = 0
    @AppStorage("isDarkMode") private var isDarkMode: Bool = true
    
    init() {
        // Customize TabBar appearance
        #if canImport(UIKit)
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.black.opacity(0.9))
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        #endif
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            RadarView()
                .tabItem {
                    Image(systemName: "dot.radiowaves.left.and.right")
                    Text("雷达")
                }
                .tag(0)
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("设置")
                }
                .tag(1)
        }
        .accentColor(Theme.Status.info) // Set active tab color
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: URectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: URectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        #if canImport(UIKit)
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
        #else
        var path = Path()
        path.addRoundedRect(in: rect, cornerSize: CGSize(width: radius, height: radius))
        return path
        #endif
    }
}

#if canImport(UIKit)
typealias URectCorner = UIRectCorner
#else
struct URectCorner: OptionSet {
    let rawValue: Int
    static let topLeft = URectCorner(rawValue: 1 << 0)
    static let topRight = URectCorner(rawValue: 1 << 1)
    static let bottomLeft = URectCorner(rawValue: 1 << 2)
    static let bottomRight = URectCorner(rawValue: 1 << 3)
    static let allCorners: URectCorner = [.topLeft, .topRight, .bottomLeft, .bottomRight]
}
#endif
