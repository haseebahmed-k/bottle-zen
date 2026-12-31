# Project coding rules

- Update the relevant files in `/docs/*.md` whenever architecture or gameplay behavior changes.
- Keep game rules and level generation independent of Flutter UI widgets.
- Maintain unit tests for move validation and deterministic level generation.
- Prefer immutable domain models and keep presentation-only animation out of game state.
