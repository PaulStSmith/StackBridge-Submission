# StackBridge logo concept

`stackbridge-mark-v1.png` is a transparent PNG concept generated with the built-in image tool on December 4, 2026. It combines stacked blue layers and a bridge arch. The app header, PNG favicon and touch-icon links now share the same transparent master at `stack_bridge/priv/static/images/stackbridge-logo.png`. The blue artwork has no theme-specific backing tile. Provider uploads and deployed checks are recorded below.

Prompt: Create a polished original standalone app mark for StackBridge, a developer learning platform bridging existing programming skills to a new stack. Three aligned blue architectural layers forming a bridge span with an arch-shaped negative-space opening. Compact geometric silhouette, subtle isometric geometry, cobalt #2563EB and cornflower #60A5FA, crisp vector-like edges. Transparent square canvas with even padding. No text, green, teal, surrounding tile, shadows, glow or decorative particles. Recognizable at small sizes and against white or navy.

## Deployed verification — December 4, 2026

- Azure release image: `ghcr.io/paulstsmith/stackbridge:81e8f13dddbca6c333c7baf5af9170f75211d017`.
- Live header visually checked on white/light and navy/dark surfaces; blue mark remained clear with no backing tile or alignment problem. Appearance restored to System afterward.
- The server HTML declares PNG favicon and touch-icon links. The fingerprinted favicon returned HTTP 200 with `image/png`, and its SHA-256 matched the approved master exactly. The browser extension overlays its own tab badge; this was distinguished from the unmodified server response.
- GitHub OAuth app: logo uploaded, full square crop reviewed, then “Your application logo has been updated” confirmed. Keyboard Space on the file input opened its chooser when pointer activation did not. No extension setting change was required.
- Microsoft app registration: approved PNG upload returned HTTP 204 through Graph; no credential or permission changes were made.
- Google: saved logo initially failed branding review because homepage ownership was unverified. The exact Search Console TXT proof was found already present in Cloudflare; no duplicate DNS record was added. A subsequent fresh console read showed the brand verified and awaiting publication. Published it and verified “Your branding has been verified and is being shown to users.” Audience read-back: External / In production. Provider-side propagation and individual tenant policies still apply.
- Verification baseline: 153 tests, formatting and warnings-as-errors compilation passed for the implementation; the release image published successfully. These follow-up checks changed documentation and provider appearance only.

Social button artwork: Google and GitHub SVGs from the Devicon project (MIT, matching the existing skill artwork source); Microsoft four-color window rendered as four SVG squares. Provider trademarks remain their owners property.
