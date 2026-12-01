# NovaGram dashboard UI prototype

File: `submodules/TelegramUI/Sources/NovaGram/NovaGramDashboardViewController.swift`

The Bazel `TelegramUI` target includes `Sources/**/*.swift`, so this source is picked up by the existing source glob without a separate BUILD entry.

## Prototype contents

- Native UIKit screen with dark/light system appearance.
- Scrollable dashboard and cards for NovaOSINT, security, group/channel analysis, statistics and privacy.
- Explicit notice that no chats are analyzed automatically.
- Feature status labels distinguish prototype/coming-soon modules.

## Integration status

This is a reusable view-controller prototype only. It is not yet inserted into the Telegram tab bar or presented by the application launch flow. The root tab controller currently creates its own fixed controller list in `TelegramRootController.addRootControllers`; integration requires a deliberate tab/navigation design and a compatible Display `ViewController` wrapper. Do not claim that this screen is visible in an installed app until that integration and a macOS/iOS build have been verified.

No Telegram messages, account state, network calls, or personal data are accessed by this screen.
