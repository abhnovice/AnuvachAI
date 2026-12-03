# Anuvach.AI employee app

See the [repository README](../../README.md#mobile-app) for toolchains, commands and API addresses, and [architecture](../../docs/architecture/system.md) for flowcharts.

| File in `lib/` | Purpose |
| --- | --- |
| `main.dart` | App start, sign-in gate, tabs, report form, review and details |
| `new_tabs.dart` | Check conversation, Apps tab, first-launch language choice |
| `report_voice.dart` | Live voice session |
| `profile.dart` | Employee profile, work details and sign-out |
| `reporting.dart` | API client and the saved report draft |
| `design.dart` | Theme, fonts and shared widgets |
| `l10n/` | Text in nine languages. Run `flutter gen-l10n` after editing, and add a getter to `remote_app_localizations.dart` |

Profiles, drafts and chats are saved on the device for each account. Android and iOS projects are included. Live voice is Android only.
