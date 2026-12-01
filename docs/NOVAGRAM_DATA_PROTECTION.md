# NovaGram data protection design

Status: partial implementation. A Keychain-backed generic-password store exists; production readiness and device-level behavior are not yet verified.

## Goals

- Keep message analysis local by default.
- Do not persist message bodies, URLs, usernames, or OSINT search history unless a user explicitly enables a feature that needs retention.
- Make retention and deletion behavior visible and predictable.
- Protect any necessary secrets with platform-managed secure storage.
- Never describe ordinary preferences storage as encrypted storage.

## Data classes and storage

| Data | Default handling | Permitted storage |
| --- | --- | --- |
| Pasted message text | Process in memory; discard when the screen closes | No persistence |
| Analyzer findings | Display in the current session | No persistence by default |
| API credentials and tokens | Never place in source, plist, logs, analytics, or UserDefaults | iOS Keychain only |
| Non-sensitive UI preferences | Local settings | UserDefaults; do not put secrets here |
| User-approved reports/exports | Explicit export only | User-selected destination; disclose contents |
| Public-web OSINT results | Show source URLs and retrieval time | No history until a retention setting is implemented |

## Keychain requirements

The current `NovaGramKeychainStore` implements the baseline below; remaining verification is tracked separately.
- Use a dedicated NovaGram service namespace and versioned account keys.
- Use an appropriate kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly or stricter accessibility class based on the feature's background needs; never sync secrets through iCloud by default.
- Avoid logging values, query dictionaries, tokens, or serialized secret payloads.
- Return typed errors for missing item, access denied, decode failure, and Keychain OSStatus failures.
- Support explicit credential deletion and account reset.
- Never silently fall back to UserDefaults or plaintext files when Keychain access fails.

The final accessibility class must be selected per credential after reviewing background execution requirements. Always online is not a reason to weaken Keychain protection or bypass iOS suspension.

## Consent and retention

- Every future chat/group analysis flow must identify the exact user-selected source and scope before reading content.
- No background scanning of chats, groups, channels, contacts, or other accounts.
- No automatic report, delete, ban, mass-message, or moderation action from heuristic findings.
- Any future retention feature must expose its duration, data categories, storage location, and a delete-now action before it is enabled.
- OSINT search is limited to public web sources; results must preserve provenance and must not infer private identifiers or facilitate harassment.

## Threat model

Protect against accidental disclosure through app logs, crash reports, analytics, backups, shared preferences, and unintended network transmission. This design does not claim protection against a compromised operating system, a jailbroken device, a malicious keyboard, screenshots, or a person with an unlocked device.

## Current implementation

- `NovaGramKeychainStore.swift` stores `Data` as Keychain generic-password items under a NovaGram-specific service namespace.
- It supports set/update, read, per-key delete, and a service-scoped delete-all reset; missing items and Keychain OSStatus failures are surfaced as typed errors.
- Items use a device-only accessibility class by default and are not configured for iCloud synchronization.
- There is deliberately no UserDefaults or plaintext-file fallback.
- A macOS CI job compiles this source with warnings treated as errors. This is compile validation only, not a Keychain runtime or iOS simulator test.

## Verification gates

Before calling storage encrypted or production-ready:
1. Add automated runtime tests for create/read/update/delete, missing items, malformed payloads, and OSStatus failures.
2. Inspect logs and crash-report paths for secret leakage.
3. Verify backup and device-migration behavior on supported iOS versions.
4. Run iOS simulator/device tests on the supported Xcode toolchain.
5. Document data inventory, retention, export, and deletion behavior in the UI.


Until those gates pass, NovaGram must state that encrypted persistent storage is planned, not implemented.