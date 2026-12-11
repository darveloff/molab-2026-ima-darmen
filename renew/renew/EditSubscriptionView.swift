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
    
    // True if the name is empty or only spaces
    var nameIsEmpty: Bool {
        subscription.name.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        Form {
            // Header: big icon, name, and what it costs per year
            Section {
                VStack(spacing: 10) {
                    Image(systemName: CategoryChips.icon(for: subscription.category))
                        .font(.largeTitle)
                        .foregroundStyle(.white)
                        .frame(width: 72, height: 72)
                        .background(
                            LinearGradient(colors: [Theme.purple, Theme.lavender],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                    
                    Text(nameIsEmpty ? "No name" : subscription.name)
                        .font(.title2.bold())
                    
                    Text("\((subscription.monthlyPrice * 12).formatted(.currency(code: "USD"))) per year")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }
                .frame(maxWidth: .infinity)   // center it
            }
            .listRowBackground(Color.clear)   // no card behind the header
            
            // Price, shown big
            Section("Price") {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("$")
                        .font(.title.bold())
                        .foregroundStyle(Theme.textSecondary)
                    TextField("0.00", value: $subscription.price, format: .number)
                        .font(.system(size: 40, weight: .bold))
                        .keyboardType(.decimalPad)
                }
            }
            .listRowBackground(Theme.card)
            
            // Name
            Section("Name") {
                TextField("e.g. Spotify", text: $subscription.name)
                    .font(.headline)
                
                // Warning while the name is empty
                if nameIsEmpty {
                    Text("A subscription needs a name")
                        .font(.caption)
                        .foregroundStyle(Theme.warning)
                }
            }
            .listRowBackground(Theme.card)
            
            // How often you pay: three buttons side by side
            Section("How often") {
                Picker("Billing", selection: $subscription.cycle) {
                    ForEach(BillingCycle.allCases, id: \.self) { option in
                        Text(option.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }
            .listRowBackground(Theme.card)
            
            // Category chips (shared with other screens, see CategoryChips.swift)
            Section("Category") {
                CategoryChips(selection: $subscription.category)
            }
            .listRowBackground(Theme.card)
            
            // Dates
            Section("Payment") {
                Toggle("Free trial", isOn: $subscription.isFreeTrial)
                DatePicker(subscription.isFreeTrial ? "Trial ends" : "Next payment",
                           selection: $subscription.nextPaymentDate,
                           displayedComponents: .date)
            }
            .listRowBackground(Theme.card)
            
            // Delete button: red text on a soft red background
            Section {
                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    Label("Delete Subscription", systemImage: "trash")
                        .font(.headline)
                        .frame(maxWidth: .infinity)   // center it
                }
            }
            .listRowBackground(Theme.alert.opacity(0.15))
        }
        .scrollContentBackground(.hidden)   // hide the default black background
        .background(Theme.background)       // use our dark color
        .tint(Theme.purple)
        .navigationTitle("Edit")
        .navigationBarTitleDisplayMode(.inline)
        // Hide the back button while the name is empty, so you can't leave without one
        .navigationBarBackButtonHidden(nameIsEmpty)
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
