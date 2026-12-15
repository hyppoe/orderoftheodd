# Handoff — 007C (implemented, awaiting manual approval)

Branch `milestone/007c`. 007B is approved and committed (`66f82ae`); `v0.7a` is the older restore point. 007C is **not committed**. Nothing pushed or merged.

## Design decisions
- Kits (signature first): pigeon dive_bomb, delivery, wing_gust / lightweight, shiny_things, royal_presence. moth hypnotic_dust, guiding_light, silk_cocoon / drawn_to_light, lingering_dust, soft_glow. mermaid sirens_call, bubble_prison, undertow / resonance, encore, pearl_diver. ghost possession, haunting, fright_wail / between_worlds, skittish, long_shadow. nobody adds scrap_toss, paper_whirl / making_do, seam, lining. puddle adds riptide / fluid_form, skate, eddy.
- Control effects live on enemy fighters (confused, charmed, weak, haunted). Bosses (anything with a `state`) ignore confusion, charm, possession and immobilize; heavy foes (resistance <= .5) get half duration.
- Possession: the hero stays the controller (camera and input unchanged), the host follows with its own AI off, and hits on the hero land on the host. Ends on time, re-cast, dodge or host death.
- Toaster's interim unlock ends once Mermaid exists (user decision): now Mermaid rank A. Already-unlocked Toasters stay.

## Status
- [x] Art, mechanics, four kits, completed Nobody/Puddle kits, unlocks, mastery, exploration, saves.
- [x] Tests and captures; details and known limitations in `docs/PROMPT_007C_REPORT.md`.
- [ ] Manual gameplay approval. Stop here until then; do not start DJ, Necromancer or Hyppoe.

## Resume
- New tests: `tests/kits007c.gd` (windowed), `tests/record007c.gd` (movie).
- Test runs overwrite tracked screenshots; restore them with `git checkout -- 'tests/*.png'`.
- `play`'s "window" check fails on this laptop for 007B too.
