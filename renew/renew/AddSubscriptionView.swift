import SwiftUI
import SwiftData
import PhotosUI

struct AddSubscriptionView: View{
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    @State private var name  = ""
    @State private var price: Double? = nil   // nil = nothing typed yet, so the field starts empty
    @State private var cycle = BillingCycle.monthly
    @State private var category = "Streaming"
    @State private var nextPaymentDate = Date()
    @State private var isFreeTrial = false
    
    // For screenshot scanning
    @State private var selectedPhoto: PhotosPickerItem?   // the photo you picked
    @State private var isScanning = false                 // true while reading the picture
    @State private var scanMessage: String?               // the result message under the button
    
    // For the duplicate warning
    @Query private var existingSubscriptions: [Subscription]   // everything already saved
    @State private var showDuplicateAlert = false
    
    var body: some View {
        Form {
            // Screenshot scanning
            Section {
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Label("Fill from screenshot", systemImage: "text.viewfinder")
                }
                
                if isScanning {
                    HStack(spacing: 8) {
                        ProgressView()
                        Text("Reading your screenshot...")
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                
                if let scanMessage {
                    Text(scanMessage)
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            
            // Basic info
            Section("Details") {
                TextField("Name, e.g. Spotify", text: $name)
                TextField("Price in $", value: $price, format: .number)
                    .keyboardType(.decimalPad)
                
                // Hint shown until a real price is typed
                if (price ?? 0) <= 0 {
                    Text("Enter a price to save")
                        .font(.caption)
                        .foregroundStyle(Theme.warning)
                }
                
                // Pick how often you pay
                Picker("Billing", selection: $cycle) {
                    ForEach(BillingCycle.allCases, id: \.self) { option in
                        Text(option.rawValue)
                    }
                }
                
                // NEW: pick a category from the list in Subscription.swift
                Picker("Category", selection: $category) {
                    ForEach(Subscription.categories, id: \.self) { option in
                        Text(option)
                    }
                }
            }
            
            // Dates
            Section("Payment") {
                Toggle("Free trial", isOn: $isFreeTrial)
                DatePicker(isFreeTrial ? "Trial ends" : "Next payment",
                           selection: $nextPaymentDate,
                           displayedComponents: .date)
            }
        }
        .tint(Theme.purple)
        // When you pick a photo, start scanning it
        .onChange(of: selectedPhoto) { oldValue, newValue in
            if let newValue {
                Task {
                    await scan(newValue)
                }
            }
        }
        // Shown when you try to save a name you already have
        .alert("You already have \(name)", isPresented: $showDuplicateAlert) {
            Button("Add Anyway") {
                save()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Do you want to add it again?")
        }
        
        .navigationTitle("New Subscription")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: saveTapped)
                    .disabled(name.isEmpty || (price ?? 0) <= 0)   // need a name AND a price above 0
            }
        }
    }
    
    // Runs when you tap Save: warn first if this name already exists
    private func saveTapped() {
        if isDuplicate() {
            showDuplicateAlert = true   // ask first
        } else {
            save()                      // no duplicate: save right away
        }
    }
    
    // True if a subscription with the same name is already saved.
    // Capital letters and extra spaces are ignored, so "spotify " matches "Spotify".
    private func isDuplicate() -> Bool {
        let newName = name.trimmingCharacters(in: .whitespaces).lowercased()
        for subscription in existingSubscriptions {
            if subscription.name.trimmingCharacters(in: .whitespaces).lowercased() == newName {
                return true
            }
        }
        return false
    }
    
    
    private func save() {
        NotificationManager.requestPermission()   // NEW: asks once, the first time you save
        let newSubscription = Subscription(name: name, price: price ?? 0, cycle: cycle, category: category, nextPaymentDate: nextPaymentDate, isFreeTrial: isFreeTrial)
        newSubscription.moveDateForwardIfPassed()   // NEW: if you picked a past date, jump to the next renewal
        context.insert(newSubscription)
        dismiss()
    }
    
    // Loads the picked photo, reads its text, and fills in the form.
    private func scan(_ item: PhotosPickerItem) async {
        isScanning = true
        scanMessage = nil
        
        // 1. Load the photo
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else {
            scanMessage = "I couldn't open that image. Try another one."
            isScanning = false
            return
        }
        
        // 2. Read the text in it
        let lines = await ScreenshotScanner.readText(from: image)
        if lines.isEmpty {
            scanMessage = "I couldn't find any text. Try a clearer screenshot."
            isScanning = false
            return
        }
        
        // 3. Find subscription details and fill in only what was found
        let found = SubscriptionParser.parse(lines)
        var filledIn: [String] = []
        
        if let foundName = found.name {
            name = foundName
            filledIn.append("name")
        }
        if let foundCategory = found.category {
            category = foundCategory
        }
        if let foundPrice = found.price {
            price = foundPrice
            filledIn.append("price")
        }
        if let foundCycle = found.cycle {
            cycle = foundCycle
            filledIn.append("billing")
        }
        if let foundDate = found.nextPaymentDate {
            nextPaymentDate = foundDate
            filledIn.append("date")
        }
        if found.isFreeTrial {
            isFreeTrial = true
        }
        
        // 4. Tell the user what happened
        if filledIn.isEmpty {
            scanMessage = "I couldn't find subscription details. Please fill them in yourself."
        } else {
            scanMessage = "Found: " + filledIn.joined(separator: ", ") + ". Please check everything before saving."
        }
        isScanning = false
        selectedPhoto = nil   // lets you pick the same photo again
    }
}
