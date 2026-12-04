import SwiftUI
import SwiftData

struct SubscriptionListView: View {
    @Query(sort: \Subscription.nextPaymentDate) private var subscriptions: [Subscription]
    @State private var showAddForm = false
    
    var monthlyTotal: Double {
        var total = 0.0
        for subscription in subscriptions {
            total += subscription.monthlyPrice
        }
        return total
    }
    
    var body: some View {
        NavigationStack{
            List {
                Section{
                    VStack(alignment: .leading,spacing: 4) {
                        Text("You spend per month")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(monthlyTotal, format: .currency(code:"USD"))
                            .font(.largeTitle.bold())
                        Text("That is \((monthlyTotal*12).formatted(.currency(code:"USD"))) per year")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                }
                Section ("Subscriptions") {
                    ForEach(subscriptions) { subscription in SubscriptionRow(subscription: subscription)
                    }
                }
            }
            .navigationTitle("Renew")
            .toolbar {
                Button{
                    showAddForm = true
                } label: {
                    Image(systemName:"plus")
                }
            }
            .sheet(isPresented:$showAddForm) {
                NavigationStack {
                    AddSubscriptionView()
                }
            }
        }
    }
}

struct SubscriptionRow: View {
    let subscription: Subscription
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(subscription.name)
                    .font(.headline)
                Text(dueText)
                    .font(.caption)
                    .foregroundStyle(subscription.isFreeTrial ? .orange: .secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(subscription.price, format: .currency(code: "USD"))
                Text(subscription.cycle.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    var dueText: String {
        let label = subscription.isFreeTrial ? "Trial ends" : "Renews"
        let days = subscription.daysUntilPayment
        if days < 0 {
            return "\(label) date has passed"
        } else if days == 0 {
            return "\(label) today"
        } else if days == 1 {
            return "\(label) tomorrow"
        } else {
            return "\(label) in \(days) days"

        }
    }
}
