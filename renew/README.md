
# Renew
**Stay subscribed to what matters.**
Renew is an iPhone app that helps you keep track of your subscriptions: Spotify, Netflix, ChatGPT, and others. It shows how much you spend, reminds you before things renew, and can read subscription details from a screenshot.

## What the app can do

- **Track subscriptions**: add a name, price, how often you pay (weekly, monthly or yearly), category and next payment date.
- **See your spending**: a big purple card shows how much you spend per month and per year.
- **See what's coming up**: a "Coming up this week" card shows what will be charged in the next 7 days.
- **Spending chart**: a donut chart shows which categories cost the most (Music, AI, Streaming…).
- **Scan a screenshot**: take a screenshot of a subscription page, pick it in the app, and Renew fills in the name, price, billing and date for you.
- **Reminders**: the app sends a notification before a subscription renews. You can choose how many days before, in Settings. Free trials get an extra reminder 1 day before they end.
- **Dates update themselves**: when a payment date passes, it moves forward to the next one (for example Dec 30 → Jan 30).
- **Edit and delete**: tap a subscription to edit it, or swipe left to delete it.
- **Duplicate warning**: if you add something you already have, the app asks first.
- **Private**: everything stays on the phone. No account, no internet, no bank connection.

## How it works
The app is built with **Swift** and **SwiftUI**, using only Apple's own tools:

| Tool | What I used it for |
|---|---|
| SwiftData | Saving subscriptions on the phone |
| Vision | Reading text from screenshots |
| UserNotifications | Renewal reminders |
| Charts | The spending donut chart |
| PhotosUI | Picking a screenshot from Photos |

### Main files
| File | What it does |
|---|---|
| `Subscription.swift` | Describes a subscription and does the math (monthly price, days left, moving dates forward) |
| `SubscriptionListView.swift` | The main screen with the totals, chart and list |
| `AddSubscriptionView.swift` | The form for adding a subscription, including the screenshot button |
| `EditSubscriptionView.swift` | Changing or deleting a subscription |
| `ScreenshotScanner.swift` | Reads all the text in a picture |
| `SubscriptionParser.swift` | Finds the name, price, billing and date in that text |
| `NotificationManager.swift` | Schedules the reminders |
| `SpendingChartView.swift` | The donut chart |
| `DueThisWeekCard.swift` | The "Coming up this week" card |
| `SettingsView.swift` | Choosing when reminders come |
| `MascotView.swift` | The floating purple mascot |
| `Theme.swift` | All the colors in one place |

### How screenshot scanning works
1. You pick a screenshot.
2. Apple's **Vision** reads all the text in it, on the phone itself.
3. My parser looks through the text for:
   - **Name**: a known service name, like "Netflix", or a clue like "Premium Student" for Spotify (Spotify only shows its logo, and the scanner can't read logos).
   - **Price**: a dollar amount like `$2.49`, skipping lines about "credits".
   - **Billing**: words like "/month", "per year" or "weekly".
   - **Date**: a date near words like "renews" or "next billing".
4. It fills in **only** what it found. Anything missing stays empty, so the app never guesses.

### How reminders work
When you leave the app, it deletes all old reminders and creates new ones from your current list. That way, edits and deletes are always up to date. iOS shows the reminder at 9:00 AM on the right day, even if the app is closed.

## What was hard
- **Curly braces `{ }`**: my most common error. When I pasted code in the wrong spot, a `}` ended up in the wrong place, and Xcode showed confusing errors like "Expected declaration". I learned that every `{` needs a matching `}`, and that double-clicking a `{` in Xcode shows where its block ends.
- **Changing saved data**: I had a typo, "Montly" instead of "Monthly". After I fixed it, the old saved data didn't match anymore and the app could crash. I had to delete the app and start fresh. Changing how data is saved is risky once you already have data.
- **Screenshot scanning was harder than I expected.** Reading text was easy with Vision, but understanding it was hard:
  - Spotify's screen never says "Spotify", only the logo, so I added clue words.
  - Claude's billing page says "usage every week", and my first version thought the subscription was weekly. I changed it to only look for exact billing phrases.
  - The same page says "$100 in API credits", which isn't the price. I made the parser skip lines about credits.
  - Every app shows its billing page differently, so there's no perfect rule.
- **Dates**: months have different lengths, so "one month after Jan 31" isn't simple. I used Apple's `Calendar` instead of adding 30 days, so it works for February and leap years.
- **Xcode assets**: I dragged the mascot onto "AccentColor" by accident, and it became a broken color instead of an image.
- **Testing notifications**: waiting days for a reminder isn't practical, so I temporarily set it to fire after 10 seconds to test it.

## Next steps
Things I would add next:
1. **Group the list** into "This week", "Within a month" and "Later", so urgent renewals are at the top.
2. **Home screen widget** showing the next renewal without opening the app.
3. **Mark as cancelled and track savings**: show how much money I saved by cancelling.
4. **"Manage subscription" button** that opens the service's cancel page.
5. **Other currencies** (€, £, ₸), not only dollars.
6. **Split cost**: for shared plans like Spotify Duo, count only my share.
7. **Scan several screenshots at once.**
8. **Better scanning**: more services and clue words, or an AI model that can recognize logos (this would need internet, so I'd make it optional).

## How to run it
1. Open `renew.xcodeproj` in Xcode.
2. Pick an iPhone simulator or your own iPhone at the top.
3. Press **⌘R**.
4. On a real iPhone, choose your Apple ID under **Signing & Capabilities → Team** first.
