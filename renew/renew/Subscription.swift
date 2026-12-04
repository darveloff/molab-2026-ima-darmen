import Foundation
import SwiftData

enum BillingCycle: String, Codable, CaseIterable {
    case weekly = "Weekly"
    case monthly = "Montly"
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
        return Calendar.current.dateComponents([.day], from: today, to: paymentDay).day ?? 0
    }
}

