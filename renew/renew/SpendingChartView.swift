import SwiftUI
import Charts

// One slice of the chart: a category and how much it costs per month
struct CategoryTotal: Identifiable {
    let category: String
    let amount: Double
    var id: String { category }   // Charts needs a unique id for each slice
}

// A donut chart that shows monthly spending per category.
struct SpendingChartView: View {
    let subscriptions: [Subscription]
    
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
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Monthly spending by category")
                .font(.headline)
            
            // The donut chart
            Chart(categoryTotals) { item in
                SectorMark(
                    angle: .value("Amount", item.amount),   // bigger amount = bigger slice
                    innerRadius: .ratio(0.6),               // hole in the middle makes it a donut
                    angularInset: 2                         // small gap between slices
                )
                .cornerRadius(4)
                .foregroundStyle(by: .value("Category", item.category))  // one color per category
            }
            .chartForegroundStyleScale(range: Theme.chartColors)  // use our colors
            .frame(height: 200)
            
            // The amounts written out under the chart
            ForEach(categoryTotals) { item in
                HStack {
                    Text(item.category)
                    Spacer()
                    Text(item.amount, format: .currency(code: "USD"))
                        .foregroundStyle(Theme.textSecondary)
                }
                .font(.subheadline)
            }
        }
        .padding(.vertical, 8)
    }
}
