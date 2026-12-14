# Moodscape

A private mood check-in app for iOS 15+. It runs fine on an iPhone 7.

- **Check in**: pick how charged/bright/heavy/settled you feel, then choose the exact word from a 100-word energy × pleasantness grid. Each word has a definition.
- **Context**: tag what you're doing, who you're with and where you are (or add your own tags), plus a note. You can backdate check-ins.
- **Journal**: every check-in grouped by day. Tap one to view, edit or delete it.
- **Insights**: a five-week mood calendar, your quadrant mix, which tags tend to lift you or weigh on you, time-of-day patterns, your most frequent feelings, and a heat map of the grid.
- **Tools**: 18 short exercises (breathing with a guided animation, grounding, reframing, movement, connection, savoring), filterable by mood. Suggestions also appear right after each check-in.
- **Reminders**: morning, afternoon and evening notifications, each with an adjustable time.
- **Your data**: stored only on the phone as JSON. Export to CSV, or delete everything.

## Build

The project is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen).

**On a Mac:** `brew install xcodegen && xcodegen generate && open Moodscape.xcodeproj`, then select your iPhone and press Run (sign in with your Apple ID under Signing & Capabilities).

**Without a Mac:** push to GitHub. `.github/workflows/build-ipa.yml` builds an unsigned `Moodscape.ipa` on a macOS runner. Download it from the run's *Artifacts*.

## Install the IPA on your iPhone

The IPA is unsigned, so a sideloading tool has to sign it with your Apple ID:

1. Install [Sideloadly](https://sideloadly.io) (Windows/macOS) or AltStore/AltServer. On Linux, `AltServer-Linux` or `SideStore` work.
2. Connect the iPhone, drag in `Moodscape.ipa`, sign in with your Apple ID and install.
3. On the phone, go to Settings → General → VPN & Device Management and trust your developer profile.
4. If you use a free Apple ID, the app has to be re-signed every 7 days. Your check-ins are kept as long as you re-install over the top rather than deleting the app.
