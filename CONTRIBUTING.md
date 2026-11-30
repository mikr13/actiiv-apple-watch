# Contributing to Actiiv

Thank you for helping improve Actiiv.

## Before opening a pull request

1. Keep personal signing values in `Config/Local.xcconfig` only.
2. Add or update tests for scheduling and detector logic.
3. Run `swift test`.
4. Build the watchOS target with signing disabled.
5. Describe physical-Watch testing separately from simulator verification.

UI changes should remain readable at a glance on a small Watch display, support Reduce Motion, and avoid replacing motion guidance with paragraphs of text.

Do not commit device identifiers, developer team IDs, provisioning profiles, credentials, personal data or QA captures containing private information.
