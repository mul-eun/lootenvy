# LootEnvy

A World of Warcraft: Forever addon: when someone wins the item you rolled Need on, you sulk at them.

## What it does

- You roll **Need** on an item and someone else in your group wins it: you `/cry`, `/sigh`, `/glare` or `/groan` at the winner.
- Greed, Pass and items you win yourself don't count.
- Never the same emote twice in a row, and at most once every 20 seconds, so a bad run of rolls isn't spam.
- Works from the game's own loot message templates, so it isn't tied to English.

## Commands

- `/lootenvy on` / `/lootenvy off` (remembered between sessions)
- `/lootenvy test` sulks at your target right now
- `/lootenvy cooldown <seconds>` sets the minimum time between sulks (default 20)
- `/lootenvy` on its own shows help

## Install

Copy the `LootEnvy` folder into `World of Warcraft/_forever_/Interface/AddOns/` and restart the game.

From a clone on macOS: `./install.sh` (set `WOW_ADDONS` if your AddOns folder is elsewhere).

## How it works

### Layers

Dependencies point inward only. The domain knows nothing about WoW; only `WowGame` calls the game. See [ADR 0001](docs/adr/0001-layered-architecture.md).

```mermaid
flowchart TB
  subgraph Game["WoW client"]
    direction LR
    chat["CHAT_MSG_LOOT event"]
    api["DoEmote, GetTime,<br/>group roster, loot templates"]
  end

  subgraph App["App.lua: composition root"]
    direction LR
    events["event handlers"]
    slash["/lootenvy commands"]
    settings[("LootEnvyDB<br/>settings")]
  end

  subgraph Adapters
    direction LR
    translator["LootMessageTranslator<br/>chat line to loot event"]
    wow["WowGame<br/>only code that calls the WoW API"]
  end

  subgraph Domain["Domain: plain Lua, no WoW API"]
    direction LR
    tracker["RollTracker<br/>your recent rolls"]
    policy["EnvyPolicy<br/>is this loss worth sulking about?"]
    vocab["Vocabulary<br/>Roll, LootEvent, emotes"]
  end

  chat -- "loot line" --> events
  slash --> settings
  events --> translator
  events --> wow
  events --> tracker
  events --> policy
  translator --> vocab
  tracker --> vocab
  policy --> vocab
  wow -- "calls" --> api
```

### Losing a roll

```mermaid
sequenceDiagram
  participant G as WoW client
  participant A as App
  participant T as LootMessageTranslator
  participant R as RollTracker
  participant P as EnvyPolicy
  participant W as WowGame

  G->>A: CHAT_MSG_LOOT "You have selected Need for: [Sword]"
  A->>T: translate(line)
  T-->>A: MY_ROLL, need, [Sword]
  A->>R: record([Sword], need, now)

  G->>A: CHAT_MSG_LOOT "Thrall won: [Sword]"
  A->>T: translate(line)
  T-->>A: OTHER_WON, Thrall, [Sword]
  A->>R: rollFor([Sword], now)
  R-->>A: need
  A->>R: forget([Sword])
  A->>P: isEnvious(situation)
  P-->>A: true
  A->>P: chooseEmote(previous)
  P-->>A: GLARE
  A->>W: unitNamed("Thrall")
  W-->>A: party2
  A->>W: emote(GLARE, party2)
  W->>G: DoEmote
```

## Development

```
luajit tests/run.lua   # Lua 5.1, like the game
luacheck LootEnvy
```

The tests are split by layer: architecture rules, domain, translator, and the app against a fake game. CI runs all of them plus `luacheck`, which also enforces the layering.

## License

MIT
