import SwiftUI

struct TargetCardView: View {
    let target: Target
    
    var body: some View {
        HStack(spacing: 12) {
            // Left: Avatar Area
            ZStack(alignment: .bottomTrailing) {
                if target.isNewLead {
                    Circle()
                        .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4]))
                        .foregroundColor(Theme.Status.info)
                        .frame(width: 50, height: 50)
                        .overlay(Text("UNK").font(.caption).foregroundColor(Theme.Status.info))
                } else {
                    AsyncImage(url: URL(string: target.avatarUrl ?? "")) { phase in
                        if let image = phase.image {
                            image.resizable().aspectRatio(contentMode: .fill)
                        } else {
                            Color.gray
                        }
                    }
                    .frame(width: 50, height: 50)
                    .clipShape(Circle())
                }
                
                // Online Status
                if target.isOnline {
                    Circle()
                        .fill(Theme.Status.highInterest)
                        .frame(width: 12, height: 12)
                        .overlay(Circle().stroke(Theme.cardBackground, lineWidth: 2))
                }
            }
            
            // Middle: Info Area
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(target.isNewLead ? "Unknown #482" : target.nickname)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    TagView(target: target)
                }
                
                if target.isRisk {
                    Text("高危") // CRITICAL
                        .font(.subheadline)
                        .foregroundColor(Theme.Status.risk)
                        .fontWeight(.bold) 
                    + Text(" " + (target.lastMessage ?? ""))
                        .font(.subheadline)
                        .foregroundColor(Theme.Text.secondary)
                } else if target.isNewLead {
                    Text(target.lastMessage ?? "")
                        .font(.subheadline)
                        .foregroundColor(Theme.Status.info)
                } else {
                    Text(target.lastMessage ?? "")
                        .font(.subheadline)
                        .foregroundColor(Theme.Text.primary)
                }
                
                HStack(spacing: 4) {
                    if !target.isNewLead {
                        Text(target.lastMessageTime ?? "")
                        // Removed Phase display
                    } else {
                         Text("分析中...")
                            .foregroundColor(Theme.Status.info)
                    }
                }
                .font(.caption)
                .foregroundColor(Theme.Text.secondary)
            }
            
            Spacer()
            
            // Right: Vibe Score
            VStack(spacing: 4) {
                if target.isNewLead {
                    Text("--")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Theme.Text.secondary)
                } else {
                    // Traffic Light Logic
                    Circle()
                        .fill(target.vibeScore >= 80 ? Theme.Status.highInterest : (target.vibeScore >= 60 ? Theme.Status.mediumInterest : Theme.Status.risk))
                        .frame(width: 12, height: 12)
                        .shadow(color: target.vibeScore >= 80 ? Theme.Status.highInterest : (target.vibeScore >= 60 ? Theme.Status.mediumInterest : Theme.Status.risk), radius: 4)
                    
                    Text("\(target.vibeScore)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(target.vibeScore >= 80 ? Theme.Status.highInterest : (target.vibeScore >= 60 ? Theme.Status.mediumInterest : Theme.Status.risk))
                }
                
                Text(target.vibeScore >= 80 ? "绿灯" : (target.vibeScore >= 60 ? "黄灯" : "红灯"))
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Theme.Text.secondary)
            }
        }
        .padding(16)
        .background(Theme.cardBackground)
        .cornerRadius(16)
    }
}

struct TagView: View {
    let target: Target
    
    var text: String {
        if target.isNewLead { return "新线索" } // NEW LEAD
        if target.isRisk { return "断联风险" } // GHOSTING RISK
        if target.vibeScore >= 80 { return "极高兴趣" } // HIGH INTEREST
        return "保持中" // HOLDING
    }
    
    var color: Color {
        if target.isNewLead { return Theme.Status.info }
        if target.isRisk { return Theme.Status.risk }
        if target.vibeScore >= 80 { return Theme.Status.highInterest }
        return Theme.Status.mediumInterest
    }
    
    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .bold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(color.opacity(0.2))
            .foregroundColor(color)
            .cornerRadius(4)
    }
}
