# 1. Layered architecture with the WoW API at the edge

Date: 2026-12-14

## Context

LootEnvy reacts to loot rolls. Three things change for different reasons:

- the rules (when is a loss worth sulking about),
- the game's loot messages (wording, language, client version),
- the WoW API itself (emotes, group lookup, events).

Earlier addons (SkySpit, LightBurns) keep all of this in one file. That is fine at their size, but the rules can only be tested through a fake of the whole game.

## Decision

Split the addon into layers, with dependencies pointing inward only:

1. **Domain** (`Domain/`): vocabulary, the roll tracker and the envy policy. Plain Lua, no WoW API.
2. **Adapters** (`Adapters/`):
   - `LootMessageTranslator` turns chat lines into canonical loot events, built from the game's own message templates. Plain Lua; the templates are passed in.
   - `WowGame` is the only code that calls the WoW API.
3. **App** (`App.lua`): the composition root. Wires the layers, owns events, saved settings and slash commands.

Two fitness functions enforce this in CI:

- `luacheck` gives `Domain/` and the translator plain Lua 5.1 only, so any WoW global there is an error.
- `tests/architecture_spec.lua` fails if a file uses something from the addon namespace that lives in its own or an outer layer.

## Consequences

- The rules and the translator are tested without faking the game.
- Supporting another client language or message format touches only the translator's input, not the rules.
- More files than the single-file addons; the `.toc` load order must follow the layers (the tests load files from the `.toc`, so a wrong order fails them).
