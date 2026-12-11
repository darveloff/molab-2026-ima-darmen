import SwiftUI

// A row of round category buttons ("chips") you can scroll sideways.
// Used on the Edit screen. Example: CategoryChips(selection: $subscription.category)
struct CategoryChips: View {
    @Binding var selection: String   // the chosen category, shared with the screen that uses this
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Subscription.categories, id: \.self) { option in
                    let isSelected = selection == option
                    
                    Button {
                        selection = option
                    } label: {
                        Label(option, systemImage: CategoryChips.icon(for: option))
                            .font(.subheadline.bold())
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .foregroundStyle(isSelected ? .white : Theme.textSecondary)
                            .background(isSelected ? Theme.purple : Theme.background)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)   // so each chip is its own button inside a form
                }
            }
            .padding(.vertical, 4)
        }
        .sensoryFeedback(.selection, trigger: selection)   // small vibration when you pick one
    }
    
    // A small icon for each category. "static" means you can use it anywhere:
    // CategoryChips.icon(for: "Music") gives "music.note"
    static func icon(for category: String) -> String {
        switch category {
        case "Streaming": return "play.tv"
        case "Music": return "music.note"
        case "AI": return "sparkles"
        case "School": return "book"
        case "Gym": return "dumbbell"
        default: return "square.grid.2x2"
        }
    }
}
