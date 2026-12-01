# NovaGram dashboard UI

Files:
- `submodules/TelegramUI/Sources/NovaGram/NovaGramDashboardViewController.swift`
- `submodules/TelegramUI/Sources/NovaGram/NovaGramTabController.swift`

The Bazel `TelegramUI` target includes `Sources/**/*.swift`, so both sources are included by the existing source glob.

## Dashboard

- Native UIKit screen with dark/light system appearance.
- Scrollable dashboard and cards for NovaOSINT, security, group/channel analysis, statistics and privacy.
- Explicit notice that no chats are analyzed automatically.
- Feature status labels distinguish prototype/coming-soon modules.

## Tab integration

- `NovaGramTabController` adapts the UIKit dashboard to Telegram's Display `ViewController` tab architecture.
- `TelegramRootController.addRootControllers` adds NovaGram after Chats.
- `TelegramRootController.updateRootControllers` preserves the NovaGram tab when the optional Calls/News tabs are toggled.
- The existing Chats tab remains the initial selection; settings restoration continues to select Settings.

## Current limitations

This is a navigation-integrated UI prototype, not a completed feature suite. NovaOSINT, group/channel analysis, statistics and privacy cards are informational placeholders. The message risk analyzer remains a separate local Foundation module and is not yet connected to this screen or to Telegram message retrieval.

No chat is inspected automatically. A future integration must require explicit source selection and explain the data being processed. No Xcode/iOS simulator build has yet been verified, so runtime rendering and tab behavior still require a macOS build and device/simulator test.
