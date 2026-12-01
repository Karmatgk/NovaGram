# NovaGram implementation status

Updated: 2026-12-02

## Completed in `novagram/architecture-v1`

- Architecture specification: `docs/NOVAGRAM_ARCHITECTURE.md`.
- Initial source/build/dependency audit: `docs/REPOSITORY_AUDIT.md`.
- NovaGram-only development configuration template with placeholders:
  `build-system/novagram-development-configuration.template.json`.
- Configuration handling and credential safety notes:
  `docs/NOVAGRAM_CONFIGURATION.md`.
- Static validator: `ci/validate_novagram_config.py`.
- GitHub Actions validation workflow:
  `.github/workflows/novagram-validation.yml`.

## Local validation performed

The validator logic and JSON template were exercised in an isolated Python environment. It passed and reported:
`NovaGram development configuration template: OK (placeholders only)`.

This is a local static check, not a reported GitHub Actions run.

## Not yet completed

- No Xcode project generation or iOS simulator/device build has been executed; a user-testable iPhone build is not available yet.
- No NovaGram Telegram API credentials or Apple Team ID have been supplied.
- No signing profiles, push notification entitlement or App Store configuration have been created.
- A NovaGram dashboard prototype is present and wired into the Telegram root tab list; runtime rendering and tab behavior are not yet verified.
- Full upstream/submodule license and vulnerability review remains outstanding.

## Next technical gate

Confirm the upstream license obligations and the exact supported macOS/Xcode runner image for the toolchain pinned in `versions.json`. Then run a macOS simulator build using a privately populated NovaGram development configuration. Never use the upstream Telegram App Store configuration for NovaGram.

## First source-code module

- Added `submodules/TelegramUI/Sources/NovaGram/NovaGramMessageRiskAnalyzer.swift`.
- The file is included by the existing `submodules/TelegramUI/BUILD` source glob (`Sources/**/*.swift`); no Bazel target wiring change was needed.
- The analyzer is Foundation-only and performs deterministic, local heuristics on a message string supplied by its caller.
- Initial rules flag possible password/login-code requests, urgent account threats, prize/payment bait, IP-address links, punycode hosts and Telegram-lookalike hostnames.
- Findings include rule IDs, severity, explanation and matched indicators. Results are advisory only; no messages are sent, reported, deleted or moderated.
- Added smoke tests in `ci/NovaGramAnalyzerSmokeTests.swift`.
- Updated `.github/workflows/novagram-validation.yml` to compile with Swift 6.2.1 using warnings as errors and run smoke tests.
- Local verification in this environment: `swiftc -warnings-as-errors` succeeded and all smoke tests passed.

## Remaining integration work

- The analyzer is a reusable code foundation, not yet connected to Telegram message retrieval or a visible UI.
- Do not analyze chats automatically. The future UI must let the user explicitly select a chat/message and explain what data is processed.
- The full iOS/Bazel app build is still not verified. The Linux smoke test does not replace the required macOS/Xcode simulator build.

## UI integration update

- Added `NovaGramDashboardViewController.swift` with a native dashboard for the planned modules.
- Added `NovaGramTabController.swift`, a Display `ViewController` adapter that embeds the UIKit dashboard.
- Registered the NovaGram tab in `TelegramRootController.addRootControllers` and retained it in `updateRootControllers`.
- Updated `docs/NOVAGRAM_UI.md` with the integration boundary and remaining limitations.

This is source-level integration only. No macOS/Xcode build or simulator/device run has been performed for this change. The dashboard cards are still placeholders; the local message analyzer is not yet connected to the screen.

## Security Center integration update

- Added `NovaGramSecurityCenterViewController.swift`.
- Connected the dashboard's Security Center card to the new screen.
- The user explicitly pastes text and starts analysis; the screen invokes the local `NovaGramMessageRiskAnalyzer` and displays rule IDs' human-readable titles, severity, explanations and matched indicators.
- The screen does not read Telegram chats or send content to a server. It performs no automatic moderation, reporting or deletion.
- Updated `docs/NOVAGRAM_UI.md` with scope and limitations.

The UI source has not yet been compiled in an Xcode/macOS app build. GitHub's existing validation workflow only covers the configuration validator and Foundation analyzer smoke tests; it does not compile the UIKit dashboard or root navigation changes.


## Data protection baseline

- Added `docs/NOVAGRAM_DATA_PROTECTION.md` defining data classes, default non-retention, Keychain requirements, explicit consent boundaries, threat model and verification gates.
- The design baseline is now partially implemented by `NovaGramKeychainStore.swift`; it is not yet a complete encrypted data vault.
- The Security Center continues to process pasted text in memory and does not persist it.


## Keychain storage implementation

- Added `NovaGramKeychainStore.swift` with Keychain generic-password storage, set/update, read, per-key delete and service-scoped delete-all operations.
- Uses a NovaGram service namespace, device-only accessibility by default, typed errors, and no plaintext fallback.
- Added a macOS CI compile job for the Security-framework source. This does not yet verify runtime Keychain behavior or an iOS app build.
- Production readiness remains blocked on runtime tests, device migration/backup checks, and Xcode simulator/device validation.


## Privacy interface update

- Added `NovaGramPrivacyViewController.swift` and connected the dashboard privacy card.
- The screen documents current handling of pasted text, chats/channels, OSINT history and app secrets.
- Added a confirmation flow to delete only NovaGram's dedicated Keychain service entries; it does not touch Telegram data or other Keychain services.
- Retention settings and persistent analysis history remain unimplemented and are labelled accordingly.
- Updated `docs/NOVAGRAM_UI.md`.


## NovaOSINT MVP update

- Added `NovaGramOSINTQueryBuilder.swift` to validate a public username and build HTTPS exact-match and @mention searches for DuckDuckGo, Google and Bing.
- Added `NovaGramOSINTViewController.swift` and connected the NovaOSINT dashboard card.
- Search is user-triggered. Search providers render their own results; NovaGram does not scrape pages, access private accounts, use leaked databases or infer identity from username matches.
- Added query-builder smoke tests to `ci/NovaGramAnalyzerSmokeTests.swift` and included the source in the CI compile command.
- Local Swift 6.2.1 `-warnings-as-errors` check of the Foundation query builder and its positive/negative test cases passed.
- Search-result aggregation, source/time provenance records, confidence scoring and history are not implemented yet.
- UIKit source still requires a full Xcode/iOS build and simulator/device verification.


## NovaOSINT evidence model update

- Added `NovaGramOSINTEvidence.swift`, a Foundation-only validated record for a public source title, HTTP(S) URL, checked-at timestamp, confidence level and analyst note.
- Rejects blank titles, non-web schemes, missing hosts and embedded URL credentials.
- Records are in-memory data structures only; there is no persistence, automatic page fetching, scraping or identity attribution.
- Added positive and negative validation smoke tests and included the model in the Ubuntu Swift CI compile command.
- Added a manual evidence capture form in NovaGramOSINTViewController: title, public URL, confidence and note. Records show their check time and open the source URL when tapped.
- Evidence is session-only and disappears when the screen closes; persistent history, aggregation and sync remain unimplemented.

## Current CI / test readiness

- The latest validation runs have been queued by GitHub Actions; no successful completion has been confirmed yet.
- CI covers the Foundation analyzer, query builder and evidence model, a macOS compile-only check for the Keychain store, and a new iOS Simulator SDK compile step for the NovaGram UIKit screens.
- The UIKit compile step is not a full Telegram/Bazel app build and does not launch a simulator. A signed iPhone test build is not available yet.


## OSINT evidence capture UI

- Extended `NovaGramOSINTViewController.swift` with a manual evidence form and an in-session list.
- The analyst enters a title, a public HTTP(S) source URL, an optional note and a manually selected confidence level (not an automated score).
- The model validates URL scheme/host and rejects embedded URL credentials; each record includes its capture timestamp.
- Tapping a recorded source opens that URL. No automatic fetching or scraping is performed.
- Records remain in memory only for the lifetime of the screen, can be explicitly cleared, and are not written to disk or synchronized.

## iOS source compile gate

- Added a macOS GitHub Actions job that invokes the iOS Simulator SDK Swift compiler for the NovaGram UIKit screens and their Foundation/Keychain dependencies.
- This is a stronger source-level check, but it does not build the complete Telegram app, generate an IPA, install on a device or validate runtime navigation.


## Manual group and channel audit MVP

- Added `NovaGramCommunityAuditParser.swift` to split pasted text into posts separated by blank lines while preserving line breaks within each post.
- Added parser smoke tests for multiple posts, multiline posts, repeated blank lines and empty input; local Swift 6.2.1 compile and test passed.
- Added `NovaGramCommunityAuditViewController.swift` with source type selection, optional source label, explicit paste-and-analyze action, per-post findings and summary counts.
- Connected the dashboard's Groups and Channels card to the new screen.
- The module reads no Telegram data and makes no network requests; it analyzes only text explicitly pasted by the user. It does not automate moderation or reporting.
- Added parser and UIKit screen to their respective CI compile steps. GitHub Actions runs are still queued; no CI success has been confirmed.
