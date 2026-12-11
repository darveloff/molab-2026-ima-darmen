import SwiftUI
import SwiftData
import UserNotifications

// The Settings screen: reminder timing, notification status, privacy and deleting data.
struct SettingsView: View {
    // @AppStorage saves this number on the iPhone automatically.
    // NotificationManager reads the same name, "reminderDays".
    @AppStorage("reminderDays") private var reminderDays = 3
    
    @Query private var subscriptions: [Subscription]   // to count them and delete them
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    
    @State private var notificationsAllowed = true    // updated when the screen opens
    @State private var showDeleteAlert = false
    
    var body: some View {
        Form {
            // Header: the mascot
            Section {
                HStack(spacing: 12) {
                    MascotView(size: 64)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Settings")
                            .font(.title3.bold())
                        Text("Tracking \(subscriptions.count) subscriptions")
                            .font(.subheadline)
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
            }
            .listRowBackground(Color.clear)   // no card behind the header
            
            // Reminder timing: four buttons side by side
            Section {
                Picker("Remind me", selection: $reminderDays) {
                    Text("Same day").tag(0)
                    Text("1 day").tag(1)
                    Text("3 days").tag(3)
                    Text("7 days").tag(7)
                }
                .pickerStyle(.segmented)
                .sensoryFeedback(.selection, trigger: reminderDays)   // small vibration on change
                
                // Warning if notifications are turned off for Renew
                if !notificationsAllowed {
                    Button {
                        // Opens Renew's page in the iPhone Settings app
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            openURL(url)
                        }
                    } label: {
                        Label("Notifications are off. Tap to turn them on.",
                              systemImage: "bell.slash")
                            .font(.subheadline)
                            .foregroundStyle(Theme.warning)
                    }
                }
            } header: {
                Text("Remind me before a payment")
            } footer: {
                Text("Reminders come at 9:00 AM. Free trials also get an extra reminder 1 day before they end.")
            }
            .listRowBackground(Theme.card)
            
            // Privacy
            Section("Privacy") {
                infoRow(icon: "lock.fill",
                        title: "Stays on your iPhone",
                        detail: "No account, no bank connection, nothing uploaded.")
                infoRow(icon: "text.viewfinder",
                        title: "Screenshots are read on the phone",
                        detail: "Text recognition happens on this device.")
            }
            .listRowBackground(Theme.card)
            
            // Delete everything
            Section {
                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    Label("Delete all subscriptions", systemImage: "trash")
                }
                .disabled(subscriptions.isEmpty)
            }
            .listRowBackground(Theme.card)
            
            // About, small at the bottom
            Section {
                Text("Renew · Version 1.0\nStay subscribed to what matters.")
                    .font(.footnote)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            .listRowBackground(Color.clear)
        }
        .scrollContentBackground(.hidden)   // hide the default gray background
        .background(Theme.background)       // use our dark color
        .tint(Theme.purple)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)   // small title, the mascot header is the big one
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    dismiss()
                }
            }
        }
        // Ask iOS whether notifications are allowed, every time Settings opens
        .task {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            notificationsAllowed = settings.authorizationStatus != .denied
        }
        // Ask before deleting everything
        .alert("Delete all subscriptions?", isPresented: $showDeleteAlert) {
            Button("Delete All", role: .destructive) {
                deleteEverything()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This removes all \(subscriptions.count) subscriptions and their reminders. You can't undo this.")
        }
    }
    
    // One row with an icon, a title and a small explanation
    func infoRow(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Theme.purple)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.bold())
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }
    
    // Removes every subscription and every pending reminder
    func deleteEverything() {
        for subscription in subscriptions {
            context.delete(subscription)
        }
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
