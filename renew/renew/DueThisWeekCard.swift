import SwiftUI

// A card that shows what will be charged in the next 7 days.
// Example: "$22.48 due this week" with Spotify and Netflix listed below.
struct DueThisWeekCard: View {
    let subscriptions: [Subscription]
    
    // Only the subscriptions that renew from today up to 7 days from now
    var dueThisWeek: [Subscription] {
        var result: [Subscription] = []
        for subscription in subscriptions {
            let days = subscription.daysUntilPayment
            if days >= 0 && days <= 7 {
                result.append(subscription)
            }
        }
        return result
    }
    
    // The real amount that will be charged (the actual price, not the monthly share)
    var totalDue: Double {
        var total = 0.0
        for subscription in dueThisWeek {
            total += subscription.price
        }
        return total
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Title
            Label("Coming up this week", systemImage: "calendar")
                .font(.headline)
            
            if dueThisWeek.isEmpty {
                // Nothing due soon
                Text("Nothing is due in the next 7 days. Enjoy!")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textSecondary)
            } else {
                // The total, big and orange so it stands out
                VStack(alignment: .leading, spacing: 2) {
                    Text(totalDue, format: .currency(code: "USD"))
                        .font(.title.bold())
                        .foregroundStyle(Theme.warning)
                    Text("due in the next 7 days")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
                
                // One small line per subscription
                ForEach(dueThisWeek) { subscription in
                    HStack {
                        Text(subscription.name)
                        Spacer()
                        Text(whenText(for: subscription))
                            .foregroundStyle(Theme.textSecondary)
                        Text(subscription.price, format: .currency(code: "USD"))
                            .frame(minWidth: 70, alignment: .trailing)
                    }
                    .font(.subheadline)
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    // Turns a number of days into friendly words
    func whenText(for subscription: Subscription) -> String {
        let days = subscription.daysUntilPayment
        if days == 0 {
            return "Today"
        } else if days == 1 {
            return "Tomorrow"
        } else {
            return "In \(days) days"
        }
    }
}
