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

- No Xcode project generation or iOS simulator/device build has been executed.
- No NovaGram Telegram API credentials or Apple Team ID have been supplied.
- No signing profiles, push notification entitlement or App Store configuration have been created.
- No application UI or feature implementation has been changed.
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
