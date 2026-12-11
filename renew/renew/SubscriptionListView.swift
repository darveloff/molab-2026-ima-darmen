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
    
    // How many subscriptions renew in the next 7 days
    var renewingThisWeek: Int {
        var count = 0
        for subscription in subscriptions {
            if subscription.daysUntilPayment >= 0 && subscription.daysUntilPayment <= 7 {
                count += 1
            }
        }
        return count
    }
    
    // The small message under "Hey there!"
    var greetingText: String {
        if subscriptions.isEmpty {
            return "Let's add your first subscription."
        } else if renewingThisWeek == 0 {
            return "You're all caught up!"
        } else if renewingThisWeek == 1 {
            return "1 renewal coming up this week."
        } else {
            return "\(renewingThisWeek) renewals coming up this week."
        }
    }
    
    // A round button for the header.
    // isMain = true makes it purple (for +), false makes it dark (for the gear).
    func headerButton(icon: String, label: String, isMain: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(isMain ? .white : Theme.lavender)
                .frame(width: 44, height: 44)
                .background(isMain ? Theme.purple : Theme.card)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)            // so each button works on its own inside the list
        .accessibilityLabel(label)      // what VoiceOver reads out
    }
    
    
    var body: some View {
        NavigationStack {
            List {
                
                // Custom header: mascot, greeting, and our own round buttons
                Section {
                    HStack {
                        headerButton(icon: "gearshape", label: "Settings", isMain: false) {
                            showSettings = true
                        }
                        
                        Spacer()
                        
                        // The app name in the middle: "renew" in white, "." in purple
                        HStack(spacing: 0) {
                            Text("renew")
                            Text(".")
                                .foregroundStyle(Theme.purple)
                        }
                        .font(.system(.title2, design: .rounded).bold())
                        
                        Spacer()
                        
                        headerButton(icon: "plus", label: "Add subscription", isMain: true) {
                            showAddForm = true
                        }
                    }
                }
                .listRowBackground(Color.clear)   // no card behind the header
                
                
                // The big purple spending card. Tap it to see all subscriptions.
                Section {
                    NavigationLink {
                        AllSubscriptionsView()
                    } label: {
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
                            
                            // Hint so people know the card can be tapped
                            // Bottom row: the mascot in the corner + the "tap" hint
                            // Hint so people know the card can be tapped
                            if !subscriptions.isEmpty {
                                Text("Tap to see all \(subscriptions.count) subscriptions")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .padding(.top, 6)
                            }
                        }
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)   // stretch to the card's right edge
                        
                    }
                }
                .listRowBackground(
                    // The purple gradient, with the mascot peeking in from the right edge
                    LinearGradient(colors: [Theme.purple, Theme.lavender],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                        .overlay(alignment: .bottomTrailing) {
                            Image("RenewMascot")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 250, height: 250)
                                .scaleEffect(x: -1, y: 1)   // mirror it (flip left to right)
                                .offset(x: 70, y: 70)       // push it past the edge so only part shows
                        }
                        .clipped()   // cut off the part that sticks out of the card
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
                
                
                
            }
            .scrollContentBackground(.hidden)   // hide the default gray list background
            .background(Theme.background)       // use our dark color instead
            .listSectionSpacing(12)              // smaller gaps between the cards
            .contentMargins(.top, 4, for: .scrollContent)   // less empty space at the top
            .scrollEdgeEffectHidden(true, for: .top)   // removes the line at the very top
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
}
struct SubscriptionRow: View {
    let subscription: Subscription
    
    var body: some View {
        HStack(spacing: 12) {
            // Category icon in a small purple square
            Image(systemName: CategoryChips.icon(for: subscription.category))
                .font(.headline)
                .foregroundStyle(Theme.lavender)
                .frame(width: 40, height: 40)
                .background(Theme.purple.opacity(0.25))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(subscription.name)
                    .font(.headline)
                Text(dueText)
                    .font(.caption)
                    .foregroundStyle(dueColor)
            }
            
            Spacer()
            
            // Price with a short billing label, like "$2.49/mo"
            Text("\(subscription.price.formatted(.currency(code: "USD")))\(shortCycle)")
                .font(.subheadline.bold())
        }
        .padding(.vertical, 4)
    }
    
    // "/wk", "/mo" or "/yr"
    var shortCycle: String {
        switch subscription.cycle {
        case .weekly: return "/wk"
        case .monthly: return "/mo"
        case .yearly: return "/yr"
        }
    }
    
    // Orange when it's a trial or renews within 3 days, gray otherwise
    var dueColor: Color {
        if subscription.isFreeTrial || subscription.daysUntilPayment <= 3 {
            return Theme.warning
        }
        return Theme.textSecondary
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
