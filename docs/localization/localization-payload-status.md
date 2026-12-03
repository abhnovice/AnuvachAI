# Remote Config payload status

> **Out of date.** The app and the admin console now bundle their own translations. The override files here were generated earlier and do not include newer labels. On 3 December 2026 only `consentStorageTitle` and `consentStorageText` were corrected in them, because some languages claimed that reports are encrypted. If older values were published to Remote Config, they still replace the corrected text in the app. Publish the corrected values for those two keys.

`arb_overrides_ta.json` was complete for the keys declared when it was generated.

The files are in `overrides/`, and drafts are in `overrides/drafts/`. Files named `arb_overrides_<locale>.draft.json` contain only currently available bundled translations. They are incomplete for most locales and must not be used as complete replacement values in Firebase: doing so can remove existing remote overrides. See `localization-coverage.json` for the missing declared keys per locale. English is complete for the declared keys.

For Firebase, the parameter names are `arb_overrides_en`, `arb_overrides_hi`, `arb_overrides_ta`, `arb_overrides_te`, `arb_overrides_bn`, `arb_overrides_kn`, `arb_overrides_ml`, `arb_overrides_ur`, and `arb_overrides_pa`. Merge any intended changes with existing parameter values before publishing.
