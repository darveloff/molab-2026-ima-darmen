import Foundation
import SwiftData

enum BillingCycle: String, Codable, CaseIterable {
    case weekly = "Weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"
}

@Model
class Subscription {
    var name: String
    var price: Double
    var cycle: BillingCycle
    var category: String
    var nextPaymentDate: Date
    var isFreeTrial: Bool
    
    static let categories = ["Streaming", "Music", "AI", "School", "Gym", "Other"]
    
    init(name: String, price: Double, cycle: BillingCycle, category: String, nextPaymentDate: Date, isFreeTrial: Bool) {
        self.name = name
        self.price = price
        self.cycle = cycle
        self.category = category
        self.nextPaymentDate = nextPaymentDate
        self.isFreeTrial = isFreeTrial
    }
    
    var monthlyPrice: Double {
        switch cycle {
        case .weekly:
            return price * 52 / 12
        case .monthly:
            return price
        case .yearly:
            return price / 12
        }
    }
    
    var daysUntilPayment: Int {
        let today = Calendar.current.startOfDay(for: Date())
        let paymentDay = Calendar.current.startOfDay(for: nextPaymentDate)
        return Calendar.current.dateComponents([.day], from: today, to: paymentDay).day ?? 0 }
        
        
        // If the payment date has passed, move it forward to the next renewal.
        // Example: monthly, Dec 30 has passed -> Jan 30.
        // If the app wasn't opened for a long time, it keeps jumping until the date is in the future.
        func moveDateForwardIfPassed() {
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            
            // Date is today or later? Nothing to do.
            if nextPaymentDate >= today {
                return
            }
            
            // A free trial that ended becomes a normal paid subscription
            if isFreeTrial {
                isFreeTrial = false
            }
            
            // Always count from the original date, so Jan 31 gives Feb 28, then Mar 31 (not Mar 28)
            let startDate = nextPaymentDate
            var cyclesAdded = 0
            var newDate = startDate
            
            while newDate < today {
                cyclesAdded += 1
                switch cycle {
                case .weekly:
                    newDate = calendar.date(byAdding: .day, value: 7 * cyclesAdded, to: startDate) ?? today
                case .monthly:
                    newDate = calendar.date(byAdding: .month, value: cyclesAdded, to: startDate) ?? today
                case .yearly:
                    newDate = calendar.date(byAdding: .year, value: cyclesAdded, to: startDate) ?? today
                }
            }
            
            nextPaymentDate = newDate
        }
    }

