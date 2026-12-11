import SwiftUI

// A small settings screen. For now it only has the reminder timing.
struct SettingsView: View {
    // @AppStorage saves this number on the iPhone automatically.
    // NotificationManager reads the same name, "reminderDays".
    @AppStorage("reminderDays") private var reminderDays = 3
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        Form {
            Section {
                Picker("Remind me", selection: $reminderDays) {
                    Text("On the day").tag(0)
                    Text("1 day before").tag(1)
                    Text("3 days before").tag(3)
                    Text("7 days before").tag(7)
                }
            } header: {
                Text("Reminders")
            } footer: {
                Text("Free trials also get an extra reminder 1 day before they end.")
            }
        }
        .navigationTitle("Settings")
        .tint(Theme.purple)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") {
                    dismiss()
                }
            }
        }
    }
}
