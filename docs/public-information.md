# Public information for local StackBridge

Decision D36 reuses ByteForge's existing GitHub Pages website (`ByteForgeBiz/byteforgebiz.github.io`) for static public information. It does not restore StackBridge hosting, its cloud database, email delivery or paid inference. No DNS changes or new paid resources are needed.

Google's verified and published branding URLs now use:

- Homepage: `https://byteforge.biz/stackbridge/`
- Privacy: `https://byteforge.biz/stackbridge/privacy/`
- Terms: `https://byteforge.biz/stackbridge/terms/`

The existing authorized domain remains `byteforge.biz`. Local OAuth callbacks remain `http://localhost:4000/auth/{provider}/callback`; public information pages do not handle authentication. Provider scopes and credentials are unchanged.

## Updating the pages

The content source is `stack_bridge/lib/stack_bridge_web/live/information_live.ex`, also rendered inside the app. The static build exports only the three public sections, translates app navigation to public pages or local setup instructions, and copies the existing logo/favicon. It fails on unsupported HEEx expressions. There are no account forms, analytics, third-party fonts or application JavaScript in the output. The privacy notice discloses ordinary GitHub Pages request processing separately from local learning data.

```powershell
python scripts/build-public-information.py --output .tools/public-information/stackbridge
```

To publish, use a clean checkout of the existing website and pass its `stackbridge` directory as `--output`. Review and commit only that directory, preserving the existing website and history. GitHub Pages publishes the site's existing branch. Verify all three HTTPS URLs, then save Google Branding's corresponding fields and publish/resubmit if Google requires review. Brand changes can take time to appear; do not treat saving the form as proof that the live consent screen changed.

## Verification status

On December 5, 2026, the existing website's `pages build and deployment` run **47472938231** succeeded for commit **0205c1c**. All three public HTTPS pages rendered their expected content, navigation, logo and favicon declaration; the terms page was visually checked in the system dark theme. The static CSS follows the system light/dark preference.

Google saved the three URLs, completed **Verify branding**, then accepted **Publish branding**. Its final status explicitly said the branding was verified and being shown to users. A fresh real Google account chooser displayed the new `byteforge.biz/stackbridge/privacy/` and `/terms/` destinations; the approved account then signed in successfully through the localhost callback and returned to its unsubmitted onboarding. No provider permissions or credentials changed.

The export completed without dynamic expressions, and format check, warnings-as-errors compilation and all **189 tests** passed. No cloud app, database, DNS record or paid service was created. Other ByteForge website files were unchanged.
