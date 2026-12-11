import SwiftUI

// All the app's colors and sizes live here.
// Change a value here and it changes everywhere in the app.
enum Theme {
    // Colors from your spec
    static let background = Color(hex: "100E17")
    static let card = Color(hex: "211A30")
    static let purple = Color(hex: "8654F5")
    static let lavender = Color(hex: "D8C1FF")
    static let textSecondary = Color(hex: "A49AB5")
    static let warning = Color(hex: "FFB86B")
    static let alert = Color(hex: "FF707F")      // red, for delete buttons

    // Sizes
    static let cornerRadius: CGFloat = 20
    
    // Colors used for the chart slices, in order
    static let chartColors: [Color] = [
        Color(hex: "8654F5"),  // purple
        Color(hex: "D8C1FF"),  // lavender
        Color(hex: "64D9A4"),  // green
        Color(hex: "FFB86B"),  // orange
        Color(hex: "FF707F"),  // red
        Color(hex: "A875FF")   // bright purple
    ]
}

// Lets us write Color(hex: "8654F5") instead of red/green/blue numbers.
extension Color {
    init(hex: String) {
        let value = Int(hex, radix: 16) ?? 0          // turn "8654F5" into a number
        let red = Double((value >> 16) & 0xFF) / 255  // first two characters
        let green = Double((value >> 8) & 0xFF) / 255 // middle two
        let blue = Double(value & 0xFF) / 255         // last two
        self.init(red: red, green: green, blue: blue)
    }
}
