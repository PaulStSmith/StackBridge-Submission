# Skill badges

Library cards and learning studios share hexagonal stickers. Seventy-five language, framework and product skills use unmodified SVG logos from [Devicon](https://github.com/devicons/devicon/tree/32fe1d3b3f36ad11f90ab94f7db59738139c2bf6), pinned at `32fe1d3b3f36ad11f90ab94f7db59738139c2bf6`. Thirty concepts without a canonical product logo use the existing MIT-licensed Heroicons set. Concept symbols describe the skill rather than suggesting an unrelated vendor.

The explicit 105-entry mapping is `stack_bridge/priv/skill_icons.tsv`. Logos are bundled under `stack_bridge/priv/static/images/skills/`; there is no runtime icon CDN or tracking request. Devicon's MIT copyright/license is retained alongside the files in `LICENSE.devicon.txt`. Product names and logos remain the property of their respective owners; use identifies learning topics and implies no endorsement.

A blue hexagonal edge matches both application themes. The light inner face preserves original brand colors and dark marks. The visible skill name remains the accessible label; badges are decorative and do not repeat it to screen readers. Source SVGs are rendered through image elements, never injected as arbitrary markup. Tests check that every mapped asset or conceptual symbol exists.
