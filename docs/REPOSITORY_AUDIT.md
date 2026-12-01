# NovaGram 2.0 — Repository Audit

Date: 2026-12-02
Repository: Karmatgk/NovaGram
Audited ref: master
Working branch: novagram/architecture-v1

## Executive summary

The repository contains a Telegram iOS source tree and a Bazel/Xcode build system. The checked-in README describes the Telegram iOS build process and explicitly instructs downstream developers to use their own Telegram API credentials, avoid presenting the app as official Telegram, and publish their own code in accordance with applicable licenses.

A new NovaGram architecture document exists on the working branch. No application source files have been modified as part of this audit. A successful Xcode/iOS build has not been demonstrated.

## Evidence reviewed

- `README.md`: Telegram iOS compilation instructions, own API ID/hash and bundle identifier guidance, branding and license reminders.
- `versions.json`: app version 13.5; Xcode 27.1; Bazel 9.2.0 with a pinned SHA-256; macOS 27.
- `.gitmodules`: dependencies include rules_apple, rules_swift, apple_support, rules_xcodeproj, WebRTC, libvpx, dav1d, TDLib, wallet-engine, tdesktop-related components, mtproto-engine and others.
- `MODULE.bazel`: Bazel module dependencies and pinned external toolchain archives, including Lean 4.34.1 and WASI SDK 33.
- `build-system/Make/Make.py`, `BuildEnvironment.py`, `BuildConfiguration.py`, `ProjectGeneration.py`: build orchestration, version validation, app configuration parsing and Xcode project generation.
- `build-system/template_minimal_development_configuration.json`: placeholder template for a separate app bundle ID, Telegram API credentials and Apple Team ID.
- `build-system/appstore-configuration.json`: contains Telegram-branded bundle/App Store identifiers and Telegram API credentials; do not use for NovaGram.
- `.github/workflows/build.yml`: CI workflow builds using the App Store configuration and fake code-signing inputs, and publishes a release.
- `.gitignore`: excludes common generated Xcode/Bazel/build outputs and local environment files.
- `build_number_offset`: value 3731.

## Findings and risks

### R1 — CI runner and toolchain declarations disagree (high)

`versions.json` declares Xcode 27.1 and macOS 27, while `.github/workflows/build.yml` selects `macos-13`. The declared build environment and selected hosted runner are inconsistent. Confirm an available runner image that supports the exact required Xcode version before enabling CI.

### R2 — Existing workflow is Telegram release-oriented (critical)

The workflow reads `build-system/appstore-configuration.json`, builds the `Telegram` target, and creates a release named Telegram. That configuration includes Telegram's bundle ID, App Store ID and API credentials. It must not be used to ship NovaGram. Do not trigger or repurpose this release workflow for NovaGram until it is replaced with an explicitly NovaGram-scoped pipeline and separately provisioned credentials/signing.

### R3 — Workflow branch trigger excludes the working branch (medium)

The current workflow push trigger is restricted to `master`. The architecture branch will not automatically run this workflow. A dedicated non-release validation workflow should be introduced after runner/toolchain compatibility is resolved.

### R4 — License and provenance review incomplete (high)

No root `LICENSE`, `LICENSE.md` or `COPYING` file was found at the checked paths. The README contains an instruction to comply with licenses and publish downstream code. The repository's upstream origin, exact commit ancestry, all submodule revisions, license notices and redistribution obligations must be verified before distributing a binary or modified source. This audit is not a legal opinion.

### R5 — Dependency and supply-chain inventory incomplete (medium/high)

The root `.gitmodules` and `MODULE.bazel` were reviewed, but submodule commit contents, transitive dependency licenses, vulnerability advisories and reproducibility were not exhaustively audited. Preserve pinned revisions and add automated dependency/license review before release.

### R6 — Build baseline not executed (blocking)

The connector can inspect and modify repository files but does not provide an Xcode/macOS build environment. No claim is made that Bazel project generation, simulator compilation, device compilation, signing or IPA export succeeds. A macOS host/CI runner with the exact toolchain and recursively initialized submodules is required.

### R7 — Secrets and signing material require separation (high)

NovaGram must use its own Telegram API ID/hash, bundle identifier, Apple Team ID, provisioning profiles, push notification environment and signing assets. Keep credentials and signing material in protected CI secrets or local secure storage, not committed JSON, logs or source files. Treat the checked-in Telegram App Store configuration as upstream reference material only.

## Recommended implementation sequence

1. Record and verify the upstream source URL, base commit and license notices, including every submodule.
2. Select a supported macOS runner and verify Xcode 27.1/Bazel 9.2.0 availability; update CI only after confirmation.
3. Add a NovaGram-specific development configuration template containing placeholders only. Do not commit real API credentials or Apple identifiers.
4. Add a validation-only workflow for the working branch. It must not create releases, upload IPAs or use Telegram App Store credentials.
5. On a suitable macOS runner, initialize submodules recursively and run the documented project-generation command using the NovaGram development configuration.
6. Establish a clean simulator build baseline before introducing UI or feature changes.
7. Perform per-component license, security and dependency reviews before distribution.

## Current status

- GitHub installation and repository write access verified.
- Branch `novagram/architecture-v1` created.
- Architecture document committed on the working branch.
- Repository source audit completed to the extent possible through GitHub file inspection.
- No source-code modifications or application build performed.
- CI, license/provenance and build baseline remain open gates.
