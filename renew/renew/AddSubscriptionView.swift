import SwiftUI
import SwiftData

struct AddSubscriptionView: View{
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @State private var name  = ""
    @State private var price = 0.0
    @State private var cycle = BillingCycle.monthly
    @State private var category = "Streaming"
    @State private var nextPaymentDate = Date()
    @State private var isFreeTrial = false
    
    var body: some View {
        Form {
            TextField("Name, e.g. Spotify", text:$name)
            TextField("Price in $", value: $price, format: .number)
                .keyboardType(.decimalPad)
            Picker("Billing", selection: $cycle) {
                ForEach(BillingCycle.allCases, id: \.self) {
                    cycle in Text(cycle.rawValue)
                }
            }
            Toggle("Free trial", isOn: $isFreeTrial)
            DatePicker(isFreeTrial ? "Trial ends" : "Next payment", selection: $nextPaymentDate, displayedComponents: .date)
        }
        .navigationTitle("New Subscription")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .disabled(name.isEmpty)
            }
        }
    }
    
    private func save() {
        let newSubscription = Subscription(name: name, price: price, cycle: cycle, category: category, nextPaymentDate: nextPaymentDate, isFreeTrial: isFreeTrial)
        context.insert(newSubscription)
        dismiss()
    }
}
