import Foundation
import Combine
// import Supabase

class HomeViewModel: ObservableObject {
    @Published var targets: [Target] = []
    @Published var selectedFilter: String = "All"
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let supabase = SupabaseManager.shared
    
    init() {
        Task {
            await fetchTargets()
        }
    }
    
    @MainActor
    func fetchTargets() async {
        isLoading = true
        do {
            let fetchedTargets = try await supabase.fetchTargets()
            // Manually populate UI-specific mock fields if needed, or leave them as defaults
            self.targets = fetchedTargets.map { target in
                var t = target
                // For demo purposes, we can keep some hardcoded logic or defaults
                // In a real app, these would come from joined queries (e.g. last_message)
                if t.lastMessage == nil {
                    t.lastMessage = "点击查看聊天记录..."
                    t.lastMessageTime = "刚刚"
                }
                return t
            }
        } catch {
            self.errorMessage = error.localizedDescription
            print("Error fetching targets: \(error)")
        }
        isLoading = false
    }
    
    var filteredTargets: [Target] {
        return targets
    }
    
    var highPriorityTargets: [Target] {
        return targets.filter { $0.vibeScore >= 60 }
    }
    
    var riskTargets: [Target] {
        return targets.filter { $0.vibeScore < 60 && $0.vibeScore > 0 }
    }
    
    var newLeads: [Target] {
        return targets.filter { $0.vibeScore == 0 }
    }
}
