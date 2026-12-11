import Foundation

// What the parser found in a screenshot.
// Every field is optional (?): nil means "not found", so we never make anything up.
struct ScannedSubscription {
    var name: String?
    var category: String?
    var price: Double?
    var cycle: BillingCycle?
    var nextPaymentDate: Date?
    var isFreeTrial = false
}

// Turns lines of text from ScreenshotScanner into subscription details.
enum SubscriptionParser {
    
    // Known services and their category. Add your own here.
    static let knownServices: [String: String] = [
        "Netflix": "Streaming",
        "Disney+": "Streaming",
        "Apple TV": "Streaming",
        "YouTube Premium": "Streaming",
        "Amazon Prime": "Streaming",
        "Spotify": "Music",
        "Apple Music": "Music",
        "ChatGPT": "AI",
        "Claude": "AI",
        "Notion": "School",
        "Duolingo": "School",
        "Canva": "Other",
        "Figma": "Other",
        "iCloud": "Other",
        "Google One": "Other",
        "Microsoft 365": "Other",
        "Adobe": "Other",
        "PlayStation Plus": "Other",
        "Xbox Game Pass": "Other",
        "Discord Nitro": "Other"
    ]
    
    // The main function: give it the lines, get back what was found.
    static func parse(_ lines: [String]) -> ScannedSubscription {
        let allText = lines.joined(separator: "\n")
        
        var result = ScannedSubscription()
        result.name = findServiceName(in: allText)
        if let name = result.name {
            result.category = knownServices[name]
        }
        result.price = findPrice(in: lines)
        result.cycle = findCycle(in: allText)
        result.nextPaymentDate = findRenewalDate(in: lines)
        result.isFreeTrial = allText.lowercased().contains("trial")
        return result
    }
    
    // Looks for a known service name anywhere in the text.
    static func findServiceName(in text: String) -> String? {
        for service in knownServices.keys {
            if text.localizedCaseInsensitiveContains(service) {
                return service
            }
        }
        return nil   // unknown service: the user types the name
    }
    
    // Finds a price like "$9.99", "$ 120", "9.99 USD" or "USD 9.99".
    static func findPrice(in lines: [String]) -> Double? {
        let patterns = [
            #"\$\s?(\d+(?:[.,]\d{1,2})?)"#,          // $9.99
            #"(\d+(?:[.,]\d{1,2})?)\s?USD"#,         // 9.99 USD
            #"USD\s?(\d+(?:[.,]\d{1,2})?)"#          // USD 9.99
        ]
        for line in lines {
            // Skip lines about credits or balances, like "$100 USD in API credits".
            // That money is included in the plan, it isn't what you pay.
            let lower = line.lowercased()
            if lower.contains("credit") || lower.contains("balance") {
                continue
            }
            
            for pattern in patterns {
                guard let regex = try? Regex(pattern),
                      let match = line.firstMatch(of: regex),
                      let numberText = match.output[1].substring else { continue }
                // Some countries write 9,99 instead of 9.99
                let cleaned = numberText.replacingOccurrences(of: ",", with: ".")
                if let price = Double(cleaned) {
                    return price
                }
            }
        }
        return nil
    }
    
    // Finds how often you pay.
    // Only exact billing phrases count, so "usage every week" is NOT mistaken for weekly billing.
    static func findCycle(in text: String) -> BillingCycle? {
        let lower = text.lowercased()
        
        let monthlyPhrases = ["/month", "/mo", "per month", "monthly", "a month", "each month"]
        let yearlyPhrases = ["/year", "/yr", "per year", "yearly", "annual", "a year", "each year"]
        let weeklyPhrases = ["/week", "/wk", "per week", "weekly", "a week"]
        
        for phrase in monthlyPhrases {
            if lower.contains(phrase) { return .monthly }
        }
        for phrase in yearlyPhrases {
            if lower.contains(phrase) { return .yearly }
        }
        for phrase in weeklyPhrases {
            if lower.contains(phrase) { return .weekly }
        }
        return nil   // not sure: the user picks it
    }
    
    // Finds the renewal date. Prefers a date near words like "Renews" or "Next billing".
    static func findRenewalDate(in lines: [String]) -> Date? {
        // NSDataDetector is Apple's tool for spotting dates written in many formats
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue) else {
            return nil
        }
        let keywords = ["renew", "next", "billing", "expire", "ends", "until"]
        var firstDateFound: Date?
        
        for index in lines.indices {
            let line = lines[index]
            let range = NSRange(line.startIndex..., in: line)
            guard let match = detector.firstMatch(in: line, range: range),
                  var date = match.date else { continue }
            
            // Phrases like "ends December 20" are read as a time span starting today.
            // In that case the date we want is the END of the span.
            if match.duration > 0 {
                date = date.addingTimeInterval(match.duration)
            }
            
            // Skip today's date (usually the clock in the status bar, like "9:41")
            if Calendar.current.isDateInToday(date) { continue }
            
            // Is a keyword on this line or the line above it?
            let previousLine = index > 0 ? lines[index - 1] : ""
            let nearbyText = (previousLine + " " + line).lowercased()
            for word in keywords {
                if nearbyText.contains(word) {
                    return date
                }
            }
            
            // Remember the first date in case no keyword is found
            if firstDateFound == nil {
                firstDateFound = date
            }
        }
        return firstDateFound
    }
}
