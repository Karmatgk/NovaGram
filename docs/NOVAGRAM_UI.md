# NovaGram dashboard and security center

Files:
- `submodules/TelegramUI/Sources/NovaGram/NovaGramDashboardViewController.swift`
- `submodules/TelegramUI/Sources/NovaGram/NovaGramTabController.swift`
- `submodules/TelegramUI/Sources/NovaGram/NovaGramSecurityCenterViewController.swift`
- `submodules/TelegramUI/Sources/NovaGram/NovaGramPrivacyViewController.swift`
- `submodules/TelegramUI/Sources/NovaGram/NovaGramKeychainStore.swift`
- `submodules/TelegramUI/Sources/NovaGram/NovaGramMessageRiskAnalyzer.swift`
- `submodules/TelegramUI/Sources/NovaGram/NovaGramOSINTViewController.swift`
- `submodules/TelegramUI/Sources/NovaGram/NovaGramOSINTQueryBuilder.swift`
- `submodules/TelegramUI/Sources/NovaGram/NovaGramOSINTEvidence.swift`

The Bazel `TelegramUI` target includes `Sources/**/*.swift`, so these sources are included by the existing source glob.

## Dashboard and navigation

- Native UIKit dashboard with system light/dark appearance.
- NovaGram is registered as a tab in `TelegramRootController.addRootControllers`.
- `updateRootControllers` retains the NovaGram tab when Calls or News visibility changes.
- The Security Center dashboard card opens the dedicated security screen.
- The Privacy and Storage card opens a dedicated privacy screen.
- The NovaOSINT card opens a username-search screen.

## Security Center

- The user must paste message text or a URL and press **Проверить текст**.
- The screen calls `NovaGramMessageRiskAnalyzer.analyze` locally.
- Results show the matched rule, severity, explanation and indicators.
- Empty input is handled explicitly; no findings are not presented as proof of safety.
- No chat history, account data, contacts, files or network services are accessed.
- No messages are sent, reported, deleted or moderated.

## Remaining limitations

The analyzer is heuristic and may produce false positives or miss malicious content. It is not a reputation service, antivirus engine or guarantee that a URL is safe. It currently recognizes a limited set of English/Russian phrases and URL patterns.

Group/channel analysis and statistics remain informational placeholders. NovaOSINT MVP accepts a public username and prepares exact-match and @mention queries for DuckDuckGo, Google and Bing. The user opens each query manually. A new evidence form lets the user record a title, public HTTP(S) URL, check timestamp, confidence level and note. Evidence records are kept only in the current screen's memory and disappear when the screen closes; the user can explicitly clear the current session. Confidence is a manual analyst estimate, not an automated score; there is no persistence or sync. NovaGram does not scrape result pages or claim that same-name results identify the same person. Privacy screen documents actual data handling and offers a scoped Keychain reset; retention controls and durable OSINT history are not implemented. There is no automatic chat scanning or integration with message retrieval.

The source-level UIKit integration has not yet been validated by a full Telegram/Bazel app build or simulator/device run. The GitHub Actions workflow now has a separate iOS Simulator SDK compile step for the NovaGram UIKit screens; this is source compilation only, not a runnable app or simulator test.
