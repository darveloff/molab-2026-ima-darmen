import SwiftUI
import SwiftData

// Screen for changing or deleting a subscription you already saved.
struct EditSubscriptionView: View {
    // @Bindable lets the form change the subscription directly.
    // SwiftData saves every change automatically, so no Save button is needed.
    @Bindable var subscription: Subscription
    
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteAlert = false
    
    var body: some View {
        Form {
            Section("Details") {
                TextField("Name", text: $subscription.name)
                TextField("Price in $", value: $subscription.price, format: .number)
                    .keyboardType(.decimalPad)
                
                Picker("Billing", selection: $subscription.cycle) {
                    ForEach(BillingCycle.allCases, id: \.self) { option in
                        Text(option.rawValue)
                    }
                }
                
                Picker("Category", selection: $subscription.category) {
                    ForEach(Subscription.categories, id: \.self) { option in
                        Text(option)
                    }
                }
            }
            
            Section("Payment") {
                Toggle("Free trial", isOn: $subscription.isFreeTrial)
                DatePicker(subscription.isFreeTrial ? "Trial ends" : "Next payment",
                           selection: $subscription.nextPaymentDate,
                           displayedComponents: .date)
            }
            
            // Delete button at the bottom
            Section {
                Button("Delete Subscription", role: .destructive) {
                    showDeleteAlert = true
                }
            }
        }
        .navigationTitle("Edit")
        .tint(Theme.purple)
        // Ask before deleting, so it can't happen by accident
        .alert("Delete this subscription?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                dismiss()                       // go back to the list first
                context.delete(subscription)    // then remove it from storage
            }
            Button("Cancel", role: .cancel) { }
        }
    }
}
