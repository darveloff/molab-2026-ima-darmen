import SwiftUI
import SwiftData

struct SubscriptionListView: View {
    @Query(sort: \Subscription.nextPaymentDate) private var subscriptions: [Subscription]
    @State private var showAddForm = false
    @State private var showSettings = false   // NEW: opens the Settings screen
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase   // tells us if the app is open or in the background
    
    var monthlyTotal: Double {
        var total = 0.0
        for subscription in subscriptions {
            total += subscription.monthlyPrice
        }
        return total
    }
    
    // Moves every passed payment date forward to its next renewal.
    func updatePassedDates() {
        for subscription in subscriptions {
            subscription.moveDateForwardIfPassed()
        }
    }
    
    
    // Called when you swipe a row left and tap Delete.
    // "offsets" says which rows were swiped.
    func deleteSubscriptions(at offsets: IndexSet) {
        for index in offsets {
            context.delete(subscriptions[index])
        }
    }
    
    var body: some View {
        NavigationStack {
            List {
                // The big purple spending card
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("You spend per month")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                        Text(monthlyTotal, format: .currency(code: "USD"))
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)
                        Text("That is \((monthlyTotal * 12).formatted(.currency(code: "USD"))) per year")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .padding(.vertical, 8)
                }
                .listRowBackground(
                    LinearGradient(colors: [Theme.purple, Theme.lavender],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                
                // What will be charged in the next 7 days
                if !subscriptions.isEmpty {
                    Section {
                        DueThisWeekCard(subscriptions: subscriptions)
                    }
                    .listRowBackground(Theme.card)
                }
                
                
                // The chart (only shown when you have subscriptions)
                if !subscriptions.isEmpty {
                    Section {
                        SpendingChartView(subscriptions: subscriptions)
                    }
                    .listRowBackground(Theme.card)
                }
                
                // The list of subscriptions
                Section("Subscriptions") {
                    // Empty state: shown only when there are no subscriptions yet
                    if subscriptions.isEmpty {
                        VStack(spacing: 12) {
                            MascotView(size: 160)
                            Text("It's a little quiet here.")
                                .font(.headline)
                            Text("Tap + to add your first subscription and I'll help you keep track of it.")
                                .font(.subheadline)
                                .foregroundStyle(Theme.textSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)   // center it in the row
                        .padding(.vertical, 16)
                    }
                    ForEach(subscriptions) { subscription in
                        // Tapping the row opens the edit screen
                        NavigationLink {
                            EditSubscriptionView(subscription: subscription)
                        } label: {
                            SubscriptionRow(subscription: subscription)
                        }
                    }
                    .onDelete(perform: deleteSubscriptions)   // swipe left to delete
                }
                .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)   // hide the default gray list background
            .background(Theme.background)       // use our dark color instead
            .navigationTitle("Renew")
            .toolbar {
                // Gear button on the left: opens Settings
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .tint(Theme.purple)
                }
                // Plus button on the right: adds a subscription
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddForm = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .tint(Theme.purple)
                }
            }
            .sheet(isPresented: $showAddForm) {
                NavigationStack {
                    AddSubscriptionView()
                }
            }
            .sheet(isPresented: $showSettings) {
                NavigationStack {
                    SettingsView()
                }
            }
        }
        .preferredColorScheme(.dark)            // always use dark mode
        // When you leave the app, rebuild all reminders from the current list
        // When the app first shows, fix any dates that have passed
        .onAppear {
            updatePassedDates()
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            // Coming back to the app (maybe days later): fix passed dates
            if newPhase == .active {
                updatePassedDates()
            }
            // Leaving the app: rebuild all reminders from the current list
            if newPhase == .background {
                NotificationManager.rescheduleAll(subscriptions)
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
                    Text("\(subscription.category) · \(dueText)")
                        .font(.caption)
                        .foregroundStyle(subscription.isFreeTrial ? Theme.warning : Theme.textSecondary)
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
}
