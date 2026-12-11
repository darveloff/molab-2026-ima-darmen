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
    
    // True if the name is empty or only spaces
    var nameIsEmpty: Bool {
        name.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        Form {
            // Header: the mascot says hi
            Section {
                HStack(spacing: 12) {
                    MascotView(size: 64)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Let's add a subscription")
                            .font(.title3.bold())
                        Text("Type it in, or let me read a screenshot.")
                            .font(.subheadline)
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }
            .listRowBackground(Color.clear)   // no card behind the header
            
            // Big purple "scan a screenshot" card
            Section {
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    scanCard
                }
                .buttonStyle(.plain)
                
                // What the scanner found (or why it failed)
                if let scanMessage {
                    Text(scanMessage)
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())      // let the card fill the whole width
            
            // Price, shown big like on the home screen
            Section("Price") {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("$")
                        .font(.title.bold())
                        .foregroundStyle(Theme.textSecondary)
                    TextField("0.00", value: $price, format: .number)
                        .font(.system(size: 40, weight: .bold))
                        .keyboardType(.decimalPad)
                }
                
                // Hint shown until a real price is typed
                if (price ?? 0) <= 0 {
                    Text("Enter a price to save")
                        .font(.caption)
                        .foregroundStyle(Theme.warning)
                }
            }
            .listRowBackground(Theme.card)
            
            // Name
            Section("Name") {
                TextField("e.g. Spotify", text: $name)
                    .font(.headline)
                
                // Hint shown until a real name is typed
                if nameIsEmpty {
                    Text("Enter a name to save")
                        .font(.caption)
                        .foregroundStyle(Theme.warning)
                }
            }
            .listRowBackground(Theme.card)
            
            // How often you pay: three buttons side by side
            Section("How often") {
                Picker("Billing", selection: $cycle) {
                    ForEach(BillingCycle.allCases, id: \.self) { option in
                        Text(option.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }
            .listRowBackground(Theme.card)
            
            // Category: a row of round buttons ("chips") you can scroll sideways
            Section("Category") {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Subscription.categories, id: \.self) { option in
                            categoryChip(option)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .listRowBackground(Theme.card)
            
            // Dates
            Section("Payment") {
                Toggle("Free trial", isOn: $isFreeTrial)
                DatePicker(isFreeTrial ? "Trial ends" : "Next payment",
                           selection: $nextPaymentDate,
                           displayedComponents: .date)
            }
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)   // hide the default gray background
        .background(Theme.background)       // use our dark color
        .tint(Theme.purple)
        .sensoryFeedback(.selection, trigger: category)   // small vibration when you pick a category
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
        .navigationBarTitleDisplayMode(.inline)   // small title, the mascot header is the big one
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: saveTapped)
                    .disabled(nameIsEmpty || (price ?? 0) <= 0)   // need a name AND a price above 0
            }
        }
    }
    
    // The purple card inside the "Fill from screenshot" button
    var scanCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "text.viewfinder")
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(.white.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Fill from screenshot")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(isScanning ? "Reading your screenshot..." : "I'll find the name, price and date")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.85))
            }
            
            Spacer()
            
            // Spinner while scanning, arrow otherwise
            if isScanning {
                ProgressView()
                    .tint(.white)
            } else {
                Image(systemName: "chevron.right")
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .padding(16)
        .background(
            LinearGradient(colors: [Theme.purple, Theme.lavender],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: Theme.cornerRadius))
    }
    
    // One round category button. Purple when selected, dark when not.
    func categoryChip(_ option: String) -> some View {
        let isSelected = category == option
        
        return Button {
            category = option
        } label: {
            Label(option, systemImage: categoryIcon(option))
                .font(.subheadline.bold())
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundStyle(isSelected ? .white : Theme.textSecondary)
                .background(isSelected ? Theme.purple : Theme.background)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)   // so each chip is its own button inside the form
    }
    
    // A small icon for each category
    func categoryIcon(_ option: String) -> String {
        switch option {
        case "Streaming": return "play.tv"
        case "Music": return "music.note"
        case "AI": return "sparkles"
        case "School": return "book"
        case "Gym": return "dumbbell"
        default: return "square.grid.2x2"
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
