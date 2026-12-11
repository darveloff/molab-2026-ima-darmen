import Foundation
import UserNotifications

// Everything about reminder notifications lives here.
enum NotificationManager {
    // How many days before a payment to remind you
    static let daysBefore = 3
    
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
            schedule(for: subscription)
        }
    }
    
    // Makes one reminder for one subscription.
    private static func schedule(for subscription: Subscription) {
        let calendar = Calendar.current
        
        // 1. Find the day that is 3 days before the payment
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
        if subscription.isFreeTrial {
            content.title = "\(subscription.name) trial ends in \(daysBefore) days"
            content.body = "Still worth keeping?"
        } else {
            content.title = "\(subscription.name) renews in \(daysBefore) days"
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
}
