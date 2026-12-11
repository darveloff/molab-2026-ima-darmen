import Foundation
import UserNotifications

// Everything about reminder notifications lives here.
enum NotificationManager {
    
    // How many days before a payment to remind you.
    // It's read from the Settings screen (saved under the name "reminderDays").
    // If you never changed it, it's 3.
    static var daysBefore: Int {
        UserDefaults.standard.object(forKey: "reminderDays") as? Int ?? 3
    }
    
    // Shows the "Allow notifications?" popup.
    // iOS only shows it the first time. After that, calling it does nothing.
    static func requestPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in }
    }
    
    // Deletes every old reminder, then makes fresh ones for the current list.
    // Doing this every time means edits and deletes are always up to date.
    static func rescheduleAll(_ subscriptions: [Subscription]) {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        for subscription in subscriptions {
            // The normal reminder, using the days from Settings
            schedule(for: subscription, daysBefore: daysBefore)
            
            // Free trials get an extra reminder 1 day before they end,
            // because that's the last chance to cancel before paying
            if subscription.isFreeTrial && daysBefore != 1 {
                schedule(for: subscription, daysBefore: 1)
            }
        }
    }
    
    // Makes one reminder for one subscription, a number of days before its payment.
    private static func schedule(for subscription: Subscription, daysBefore: Int) {
        let calendar = Calendar.current
        
        // 1. Find the reminder day (0 means the payment day itself)
        guard let reminderDay = calendar.date(byAdding: .day, value: -daysBefore,
                                              to: subscription.nextPaymentDate) else { return }
        
        // 2. Set the time to 9:00 AM on that day
        var dateParts = calendar.dateComponents([.year, .month, .day], from: reminderDay)
        dateParts.hour = 9
        dateParts.minute = 0
        
        // 3. Skip it if that moment has already passed
        guard let reminderDate = calendar.date(from: dateParts), reminderDate > Date() else { return }
        
        // 4. Write the message
        let content = UNMutableNotificationContent()
        let when = whenText(daysBefore: daysBefore)   // "today", "tomorrow" or "in 3 days"
        if subscription.isFreeTrial {
            content.title = "\(subscription.name) trial ends \(when)"
            content.body = "Still worth keeping? Cancel before it ends if not."
        } else {
            content.title = "\(subscription.name) renews \(when)"
            content.body = "You'll be charged \(subscription.price.formatted(.currency(code: "USD")))."
        }
        content.sound = .default
        
        // 5. Hand it to iOS, which shows it at the right time even if the app is closed
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateParts, repeats: false)
        let request = UNNotificationRequest(identifier: UUID().uuidString,
                                            content: content,
                                            trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
    
    // Turns a number of days into words for the notification title
    private static func whenText(daysBefore: Int) -> String {
        if daysBefore == 0 {
            return "today"
        } else if daysBefore == 1 {
            return "tomorrow"
        } else {
            return "in \(daysBefore) days"
        }
    }
}
