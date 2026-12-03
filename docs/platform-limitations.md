# Platform limitations

The report form's optional device review reads KeyguardManager.isDeviceSecure (API 23+), recording what was checked and when. It does not establish remote access, compromise or historical permission use. Separately, the Access tab queries launcher apps visible under Android package-visibility rules and shows package name, version and requested-permission grant states. It is not a complete device inventory, and a grant does not prove use. The scan is initiated by the user and stays on the device.

Reference: [Android KeyguardManager](<https://developer.android.com/reference/android/app/KeyguardManager#isDeviceSecure()>).

Android settings opens ACTION_APPLICATION_DETAILS_SETTINGS for this app. It does not change permissions or settings. The debug manifest permits local cleartext HTTP. Ordinary release builds disable it; `npm run build:mobile` explicitly enables it when building for an HTTP demo API. Optimized demo APKs retain debug-key signing; production release signing is not configured.

iOS uses manual guidance for device review and does not expose an inventory of other apps or their permissions. No automatic observation is manufactured. A Swift channel opens the app's Settings page with UIApplication.openSettingsURLString; opening may fail and is reported. A separate debug Info.plist permits local HTTP and includes a local-network explanation. Release/profile retain the normal transport policy.

The Check microphone starts a live voice session on Android after the employee allows access. Audio is streamed through the Anuvach API to Gemini Live and is not saved to a file. The session stops when the employee ends voice, leaves Check or the app loses focus. Chats are saved on the device and do not create reports. iOS voice is not implemented natively and uses text.

This Linux machine cannot validate Xcode compilation, simulator behavior, signing or physical iOS settings/network prompts. These remain pending on macOS with Xcode.

Drafts, chats and the employee profile are stored unencrypted on the device. Do not enter passwords, codes or real identifiers. Images, video and PDF files up to 8 MB can be shown to the assistant, but they are not attached to the ticket. The app interface is translated into nine languages. The translations have not been reviewed by native speakers. New reports are saved with the report language set to English; the conversation language is kept separately.

In local mode, identities and reviewer names are synthetic and there is no access control. In the hosted trial, the API verifies Firebase sign-in for two accounts. Both have employee and administrator access. CORS is a browser boundary, not access control. Triage results are suggestions and do not establish policy compliance.

Accessibility uses semantic Material controls, standard touch targets, explicit labels and scrollable layouts. React supports labelled inputs and visible keyboard focus. Screen-reader, extreme text scaling and physical-device audits still need human validation.
