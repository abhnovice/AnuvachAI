# Admin dashboard localization

The language picker saves the choice in browser localStorage. The console has nine languages, and Urdu is shown right to left. On 3 December 2026, English had 222 labels. Punjabi had 209, Hindi 200, and Tamil, Telugu, Bengali, Kannada, Malayalam and Urdu 182 each. Missing labels appear in English. The Knowledge base page and work details are translated in all nine. Some text is still written directly in the code in English. The translations have not been reviewed by native speakers.

A Firebase web app named “Anuvach Admin” is registered in project `anuvachai`.
The modular Firebase SDK fetches `arb_overrides_<locale>` for all nine supported locales
after the first render. Browser localStorage holds the last valid payload, so
cached translations are available immediately. It falls back to compiled values
if the browser disallows storage, Remote Config is unavailable, or JSON is
invalid. Fetches use
Firebase's 12-hour minimum interval.

The same Remote Config parameters are shared with mobile. Admin keys start with
`admin_` so they do not interfere with mobile values. Keep existing mobile
keys when editing a parameter. For example:

```json
{
  "check": "जाँचें",
  "admin_dashboard": "सुरक्षा डैशबोर्ड",
  "admin_allReports": "सभी रिपोर्ट",
  "admin_closed": "बंद"
}
```

Metadata keys starting with `@` and unknown keys are ignored. A published
empty object clears the overrides for that locale. The current website keys are
plain strings; ICU plural and placeholder interpolation have not been added.
Remote Config values are visible to clients and must never contain secrets.
Use Firebase console conditions if targeting only specific app installations.
