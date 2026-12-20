# THRILLVERSE™ — The Complete Virtual World

**ThrillFusion Group™ — Born in Africa. Built for the World.**
**XVERSE™ — One Platform. All the Thrill.**

> 7 interconnected zones • 24 drawing-book challenges • 6 ThrillVerse creatures • THE AKIBULA ocean festival — ALL FREE

## What is this?

The ThrillVerse is a **free-to-play** Roblox metaverse experience built by ThrillFusion Group™. Players spawn in the XVERSE Plaza — a central hub with portal arches leading to six interconnected worlds. Every zone, every creature, every customization is free. No purchase gates between worlds.

## The Worlds

### 🌐 XVERSE Plaza (Hub)
The central monument plaza. Six portal arches radiate outward, each leading to a different world. Twelve marble pillars frame the perimeter. A rotating golden ring crowns the central monument.

### 🚛 Dirtstorm XT Arena
Monster truck racing with full customization garage. 8 paint colors, 8 decals, 8 accessories. 6-gate checkpoint racing, lap timing, leaderboard. 24 drawing-book challenges across 8 children's books. 4 ramps, 10 rings, 4 portals, 8 crush targets.

### 🌊 THE AKIBULA — Afro-Caribbean Ocean Festival & Luxury Resort
Six commercial experiences built on an ocean:
- **XVERSE Ocean Festival** — floating stages and light shows
- **Grand Resort** — luxury beachfront with cabanas
- **Adrenaline at Sea** — jet ski courses and wave rider ramps
- **Heritage 54** — 54 pavilions celebrating African and Caribbean nations
- **Wellness Cove** — meditation gardens and healing fountain
- **XVERSE Ocean Arena** — competitive ocean racing

### 🦎 ThrillVerse Sanctuary
Wild creature zone with five biomes (Mud Flats, Crystal Ridge, Deep Grove, Dust Bowl, Fire Ring). Double creature population — the best place to fill the codex. All 6 species roam here: Mudcrawler, Sparkfin, Boulderback, Dustwhirl, Thrillmaw, and the legendary Goldwing.

### ⛰️ Adrenaline Peak
Mountain stunt course. 12-segment spiral ramp winding up a central mountain. Launch ramp at the summit for maximum airtime. Landing pad at the base.

### 🌿 EDO QUEST — Adventure Kingdom
A fictional Edo-inspired village with three free discovery stations: Artisan Workshop, Story Courtyard and Nature Discovery. Complete all three to earn a session-only Edo Explorer achievement. No historical or sacred imagery is reproduced. Historical interpretation and real-world tourism links require local cultural review before launch.

### 🎵 Akibula Fusion Nights
Concert and social zone. Main stage with DJ booth, speaker stacks, neon light towers in six colors. Dark neon dance floor. Music · Light · Culture.

## Portal System

Every zone has return portals back to the XVERSE Hub. Additional cross-zone shortcuts:
- Akibula ↔ Fusion Nights (walk between them)
- Dirtstorm ↔ Adrenaline Peak (stunt zone shortcut)
- Creature Sanctuary ↔ Akibula (ocean trail)

Players can also open the **World Map** (🗺️ button, bottom-right) and teleport directly to any zone.

## Project Structure (Rojo)

```
ThrillVerse/
├── default.project.json
├── src/
│   ├── server/
│   │   ├── DirtstormServer.server.lua    ← Dirtstorm XT arena + racing + challenges
│   │   └── XverseHub.server.lua          ← XVERSE hub, Akibula, Sanctuary, Peak, Fusion Nights, portals
│   ├── client/
│   │   ├── DirtstormGarage.client.lua    ← Truck garage, challenge tracker, creature codex, race HUD
│   │   └── XverseMap.client.lua          ← World map, zone banners, teleport UI, transitions
│   └── shared/
│       ├── GameConfig.lua                ← Tuning constants
│       └── Data/
│           ├── init.lua                  ← Barrel module
│           ├── ChallengeData.lua         ← 24 challenges (8 books × 3)
│           ├── CreatureData.lua          ← 6 creature species + spawn rules
│           ├── TruckData.lua             ← Truck parts + accessories
│           └── WorldData.lua             ← 7 zones + portals + Akibula sections + branding
└── README.md
```

## Setup

### With Rojo (recommended)
1. Install [Rojo](https://rojo.space) and the Roblox Studio plugin.
2. Run `rojo serve` in this directory.
3. Connect from Roblox Studio.
4. Press Play — you spawn in the XVERSE Plaza.

### Manual (no Rojo)
1. Create a new **Baseplate** experience in Roblox Studio.
2. Under **ReplicatedStorage**, create `Shared/Data/` folders and add all shared modules as ModuleScripts.
3. Under **ServerScriptService**, add both server scripts.
4. Under **StarterPlayer > StarterPlayerScripts**, add both client scripts.
5. Press Play.

## Child Safety

- **All gameplay is FREE** — no in-app purchases, no premium currency, no loot boxes
- **No purchase gates** — every zone accessible to every player immediately
- **No pay-to-win** — cosmetic customizations only
- **No data collection** — stars are session-only, no persistent data
- **No external links** — no URLs, social media, or ads
- **No trading** — items cannot be exchanged
- **No gambling** — all rewards earned through play
- **Age-appropriate** — monster trucks, ocean festivals, creatures, music

## Limitations

This is a **prototype** for Roblox Studio testing. Before publishing:

- [ ] Validate all zone loading and teleportation in Studio
- [ ] Test mobile UI scaling across all zones
- [ ] Test multiplayer with 2+ players across zones
- [ ] Performance profiling (many parts across 7 zones)
- [ ] Complete Roblox moderation and policy review
- [ ] Accessibility testing
- [ ] The truck uses simplified scripted movement
- [ ] Stars are session-only and not saved

## Credits

**ThrillFusion Group™** — a division of Kadaba Enterprise LLC
- Dirtstorm XT™ — 8-book children's drawing collection
- THE AKIBULA™ — Afro-Caribbean Ocean Festival & Luxury Resort
- XVERSE™ — ThrillFusion digital entertainment platform
- Akibula Fusion Nights™ — concert and culture event format

---

*All trademarks are property of ThrillFusion Group™ / Kadaba Enterprise LLC.*
*Original concept; not affiliated with Roblox Corporation.*

## Design direction: XVERSE experience
The supplied promotional concept is a roadmap, not a screenshot of a published experience. The eight-book themes remain free in-game challenges. This branch adds EDO QUEST as the first Nigerian-inspired expansion. Future work: original African wildlife character models, approved cultural storytelling, Lagos and other regional worlds, mobile AR tourism as a separate project. No trade, paid exclusivity, book purchase, external links or real-world prize claims in this pilot. Do not imply an official Roblox or Pokémon partnership.

See [Studio acceptance checklist](docs/edo-quest-qa.md) before merging or publishing.
