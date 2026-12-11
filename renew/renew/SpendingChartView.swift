import SwiftUI
import Charts

// One slice of the chart: a category and how much it costs per month
struct CategoryTotal: Identifiable {
    let category: String
    let amount: Double
    var id: String { category }   // Charts needs a unique id for each slice
}

// A donut chart that shows monthly spending per category.
// Tap a slice (or a category below the chart) to highlight it and see its percentage.
struct SpendingChartView: View {
    let subscriptions: [Subscription]
    
    @State private var selectedAmount: Double?     // where your finger is on the donut (set by Charts)
    @State private var selectedCategory: String?   // the highlighted category, or nil for none
    
    // Adds up the monthly price of every subscription, grouped by category.
    // Example result: Music $21.98, AI $20.00, Streaming $15.49
    var categoryTotals: [CategoryTotal] {
        var totals: [String: Double] = [:]   // e.g. ["Music": 21.98]
        
        for subscription in subscriptions {
            // "default: 0" means: start at 0 if this category isn't in the dictionary yet
            totals[subscription.category, default: 0] += subscription.monthlyPrice
        }
        
        // Turn the dictionary into a list the chart can use
        var result: [CategoryTotal] = []
        for (category, amount) in totals {
            result.append(CategoryTotal(category: category, amount: amount))
        }
        
        // Biggest category first
        return result.sorted { $0.amount > $1.amount }
    }
    
    // All categories added together (the whole donut)
    var total: Double {
        var sum = 0.0
        for item in categoryTotals {
            sum += item.amount
        }
        return sum
    }
    
    // The highlighted category's data, or nil if nothing is selected
    var selectedItem: CategoryTotal? {
        for item in categoryTotals {
            if item.category == selectedCategory {
                return item
            }
        }
        return nil
    }
    
    // Each category gets the next color from Theme.chartColors, in order.
    // The chart and the list below use this same function, so their colors always match.
    func color(for category: String) -> Color {
        var index = 0
        for item in categoryTotals {
            if item.category == category {
                break
            }
            index += 1
        }
        return Theme.chartColors[index % Theme.chartColors.count]
    }
    
    // Charts tells us a number between 0 and the total, like a position around the circle.
    // We walk around the slices, adding them up, until we pass that number.
    // Example: slices 20, 15, 10. Tapping at 27 means the second slice (20 < 27 <= 35).
    func category(atAmount amount: Double) -> String? {
        var runningTotal = 0.0
        for item in categoryTotals {
            runningTotal += item.amount
            if amount <= runningTotal {
                return item.category
            }
        }
        return nil
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Monthly spending by category")
                .font(.headline)
            
            // Donut on the left, categories on the right (saves a lot of space)
            HStack(spacing: 16) {
                // The donut chart with text in the middle
                ZStack {
                    Chart(categoryTotals) { item in
                        let isSelected = selectedCategory == item.category
                        
                        SectorMark(
                            angle: .value("Amount", item.amount),           // bigger amount = bigger slice
                            innerRadius: .ratio(0.62),                      // hole in the middle makes it a donut
                            outerRadius: .ratio(isSelected ? 1.0 : 0.9),    // the selected slice pops out a bit
                            angularInset: 2                                 // small gap between slices
                        )
                        .cornerRadius(4)
                        .foregroundStyle(color(for: item.category))
                        // Fade the other slices when one is selected
                        .opacity(selectedCategory == nil || isSelected ? 1 : 0.35)
                    }
                    .chartAngleSelection(value: $selectedAmount)   // lets you tap or drag on the donut
                    
                    centerLabel
                        .allowsHitTesting(false)   // taps go through to the chart
                }
                .frame(width: 150, height: 150)
                
                // The categories. Tap one to select it, tap again to clear.
                VStack(spacing: 10) {
                    ForEach(categoryTotals) { item in
                        Button {
                            if selectedCategory == item.category {
                                selectedCategory = nil
                            } else {
                                selectedCategory = item.category
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(color(for: item.category))
                                    .frame(width: 8, height: 8)
                                Text(item.category)
                                    .lineLimit(1)
                                Spacer(minLength: 4)
                                Text(item.amount, format: .currency(code: "USD"))
                                    .foregroundStyle(Theme.textSecondary)
                            }
                            .font(.footnote)
                            .opacity(selectedCategory == nil || selectedCategory == item.category ? 1 : 0.4)
                        }
                        .buttonStyle(.plain)   // so each row is its own button inside the list
                    }
                }
            }
            // When Charts reports a new tap position, work out which slice it is
            .onChange(of: selectedAmount) { oldValue, newValue in
                if let newValue {
                    selectedCategory = category(atAmount: newValue)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: selectedCategory)
        }
        .padding(.vertical, 4)
    }
    
    
    // The text in the middle of the donut
    var centerLabel: some View {
        VStack(spacing: 0) {
            if let item = selectedItem, total > 0 {
                // A slice is selected: show its name, percentage and amount
                Text(item.category)
                    .font(.caption2)
                    .lineLimit(1)
                Text(item.amount / total, format: .percent.precision(.fractionLength(0)))
                    .font(.title3.bold())
                    .foregroundStyle(color(for: item.category))
                Text("\(item.amount.formatted(.currency(code: "USD")))/mo")
                    .font(.caption2)
                    .foregroundStyle(Theme.textSecondary)
            } else {
                // Nothing selected: show the total
                Text("Total")
                    .font(.caption2)
                    .foregroundStyle(Theme.textSecondary)
                Text(total, format: .currency(code: "USD"))
                    .font(.subheadline.bold())
                Text("per month")
                    .font(.caption2)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .frame(width: 84)               // stay inside the hole of the donut
        .minimumScaleFactor(0.7)        // shrink the text a little if it doesn't fit
    }
        }
