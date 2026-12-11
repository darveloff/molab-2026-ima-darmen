import SwiftUI
import SwiftData

// The page that opens when you tap the purple spending card.
// Shows every subscription, split into groups by how soon it renews.
struct AllSubscriptionsView: View {
    @Query(sort: \Subscription.nextPaymentDate) private var subscriptions: [Subscription]
    @Environment(\.modelContext) private var context
    
    // Subscriptions that renew between minDays and maxDays from today.
    // Example: subscriptionsDue(from: 8, to: 30) = renewing in 8 to 30 days.
    func subscriptionsDue(from minDays: Int, to maxDays: Int) -> [Subscription] {
        var result: [Subscription] = []
        for subscription in subscriptions {
            let days = subscription.daysUntilPayment
            if days >= minDays && days <= maxDays {
                result.append(subscription)
            }
        }
        return result
    }
    
    var body: some View {
        List {
            // The three groups. Empty groups are hidden.
            groupSection("This week", subscriptionsDue(from: Int.min, to: 7))
            groupSection("Within a month", subscriptionsDue(from: 8, to: 30))
            groupSection("Later", subscriptionsDue(from: 31, to: Int.max))
        }
        .scrollContentBackground(.hidden)   // hide the default gray background
        .background(Theme.background)       // use our dark color
        .navigationTitle("All Subscriptions")
        // If you delete the last one, show a friendly message instead of a blank page
        .overlay {
            if subscriptions.isEmpty {
                ContentUnavailableView("No subscriptions",
                                       systemImage: "tray",
                                       description: Text("Tap + on the home screen to add one."))
            }
        }
    }
    
    // Builds one group of rows with a title, like "This week".
    // If the group is empty, nothing is shown at all.
    @ViewBuilder
    func groupSection(_ title: String, _ group: [Subscription]) -> some View {
        if !group.isEmpty {
            Section(title) {
                ForEach(group) { subscription in
                    // Tapping the row opens the edit screen
                    NavigationLink {
                        EditSubscriptionView(subscription: subscription)
                    } label: {
                        SubscriptionRow(subscription: subscription)
                    }
                }
                // Swipe left to delete.
                // "offsets" are positions inside THIS group, so we delete from "group".
                .onDelete { offsets in
                    for index in offsets {
                        context.delete(group[index])
                    }
                }
            }
            .listRowBackground(Theme.card)
        }
    }
}
