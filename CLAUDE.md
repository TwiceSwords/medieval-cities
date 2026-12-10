# MY_City_Wars (Medieval Cities): notes for Claude Code

Read this before doing anything in this repo. The owner is **TwiceSwords**; he talks to you casually and sometimes in Turkish-flavoured English.

## How the owner wants you to work
- **Always list the changes or decisions you made on your own initiative**, beyond what was asked. Keep the rest of the report short.
- **Ask before touching files on his PC** outside this repo, every time.
- **Never touch Windows updates** on his PC, for any reason.
- **The browser version is THE game.** All work goes into `next/index.html` unless he explicitly says "Godot".
  - The Godot port is at `C:\MY_Games_Godot\Medieval_Cities`. It is frozen at about v3.93 features.
  - When sending files to his PC: wait a few seconds after writing, then read every file back and check it matches byte for byte before saying it's done. Never blame Godot or tell him to enable "Auto Reload Scripts".
- **Don't touch the root `index.html`** (old 2D live game, v1.72, kept as a backup).
- **Before any AI logic work**, read the AI section below. If Claude's memory tool is available, also read `/areas/medieval-cities-hard-ai.md` and update it whenever an AI wish is built or changed.
- **Every change is published as a new version** (routine below). When done, tell him: "rerun the .bat, Ctrl+Shift+R, check vX.XX at top-left".
  - He plays on PC through `Play Medieval Cities 3D (web).bat`, which opens the live link in Edge `--app` mode.

## Second game: MY_(TURN_BASED)_Dungeon_Run (`dungeon/`)
- `dungeon/index.html`: a separate game built on the city game's hex system and low-poly models (2D canvas painter only, no Three.js). It does not share code at runtime: the hex helpers, `drawMesh` and the model builders were copied in.
- Plan from the owner: battle part first (test ground now), then a **town** instead of the campaign, where heroes return after clearing or failing a dungeon. Dungeons play like battles. Each side plays all its units, then ends its turn.
- Hero looks, stats and cards come from his Tabletop Simulator screenshots. Tooltip format `{cur} HP / Damage  R  xxxx(mana)`, `>> n` = move, `.melee (can move then attack)`. Card `Cost-xxx` = mana cost (he once mistyped it "Cedel"). Only level 1 values are used for now (no upgrades yet); store per-level arrays anyway.
- **Rules (same as Medieval City Wars):** each side moves every unit it has in any order, then ends its turn. Melee: move, then attack OR skill (that ends its move); can also act without moving. Ranged: move OR attack OR skill. Heroes have mana max 4, start full, +1 at the start of each of their turns.
- **Hero 1 Goldenhammer** (dwarf engineer, golden hammer + copper repair rod): 10 HP / 1 dmg, move 2, melee. Comes with **Iron giant** (separate unit, 30 / 10, move 2, melee, robot, immune to stun). Passive: giant can't move/attack beyond 3 tiles of him; dies when he dies; if it dies first it's gone forever (`giantLost`, for the town later). Skills: Repair 4 mana (robot/building within 1, +6), Crushing Iron 4 mana (giant +1 dmg this turn). Iron giant's range (automatic, no button): the 4th tile is allowed while Goldenhammer has the card's mana; entering, staying on or coming back from the 4th tile charges him once that turn (`payRange`, `g.rangeUp`). Without the mana, a giant beyond 3 tiles switches itself off (grey, "OFF" mark), like a robot with no signal. Never call this "waking" (the owner dislikes made-up words that aren't on the cards).
- **Hero 2 Berserker** (shown as a dwarf in TTS; the owner wants a **human viking** with two axes): 40 HP / 3 dmg, move 2, melee, 4 mana. Passive: a kill gives him a whole new turn (move + attack reset, no limit). Go Berserk 4 mana: basic attack, then roll d20 after every attack, 1-2 = attack again (chain, `u.chain`). Rise (passive): below 5 HP +1 dmg. Not Gonna Die (passive, 0): when a blow would kill or leave 1 HP, roll d20, 1-4 = can't be killed this round and the next (`u.undying` = round number). Upgrade stats 40/3, 40/4, 40/5, 55/5, 55/6 or 70/5.
- **Hero 3 Iron Shield** (dark-armoured dwarf, horned helm, octagonal riveted shield, green stone hammer; the TTS card title "Demir kalkan" is just Turkish for Iron Shield): 55 / 2, move 2, melee, 4 mana. Passive: ranged damage of normal units (`normalUnit`: not a hero, not a boss) does nothing to him. Hard Shield (passive): when hit in melee, roll d20, 1 (level 1) = the attacker is stunned. Shield Hit 4 mana: his basic attack, then pushes the target 1 tile straight away if there is room (`push`). Stun Lock 4 mana (costs 4,4,3,2,2): stuns an adjacent enemy, no damage. Upgrade stats 55/2, 70/2, 70/3, 85/3, 85/4 or 100/3.
- **Hero 4 Wulgraf** (dwarf miner: horned helm with a lit candle on one horn, big dark beard, bronze mail, long war pick held across his body): 45 / 2, move 2, melee, 4 mana. Passive `siege`: basic attacks hit buildings 7 more (`TYPES[x].building`; no buildings exist yet). Feel My Hammer On Your Face 3 mana: 3 damage (3..7 by level) + stun, adjacent. Daze Them All (passive): after RAAA, roll **d10**, 1 (level 1) = stun every enemy next to his landing tile. RAAA 4 mana (`target: 'tile'`, `okTile`, `jump`): jump to an empty tile within 3 (levels: 3, 4, then 4/4/5 range and may land on a non-hero, non-elite unit to kill it at a health cost; not built). It is a skill, so it ends his turn's actions. Upgrade stats 45/2, 60/2, 60/3, 75/3, 75/4 or 90/3.
- **Hero 5 Paladin** (bald human knight with a halo, leather + steel, big silver pauldron, red tabard, mace, round red shield with a white cross): 40 / 2, move 2, melee, 4 mana. Passive `holyblock`: 50% chance to block a direct attack (every basic attack goes through `land()`, which also handles guards and Iron Shield). Paladin Chain 4 mana: pulls an ally or enemy within 1 (1..5 by level) to the empty tile next to him nearest to it, then stuns it. Im Gonna Tank 4 mana: guards 1 ally within 5 (`t.guard = {by, left}`), the next 1 (1,2,2,3,3) direct attack hits him instead; levels 3+ halve that damage (not built); the green shield token in TTS is drawn over the guarded ally. The Blessing of the Paladin: pick 1-4 mana (`pick`, `data-amt`), heals every ally within 1 (1..5) but not himself by that much. Upgrade stats 40/2, 40/3, 50/3, 60/3, 60/4 or 70/3.
- **Hero 6 Mage** (hooded human, long dark brown coat over a cream tunic, face in shadow, a staff with a blue stone in each hand): 20 / 2, move 2, **ranged 5** (magic bolt), 4 mana. Passive card `reserve` is an active button "Mana reserve" (`convert`, `hpCost` 15, `free`: does not use his action): pay 15 HP to refill mana; needs more than 15 HP. Fireball 3 mana (`target: 'tile'`, `anyTile`, `blast: 1`): any tile within 5 (no line of sight needed), 4 damage there and 2 on the ring around it, friends included (levels 4/2, 5/2, 6/3, 7/3, 8/4). Flash 3 mana: teleport to an empty tile within 2 (2..6). Heal 3 mana: an ally (himself too) within 5 for 2 (2,4,6,8,10). Upgrade stats 20/2, 25/2, 25/3, 30/3, 30/4 or 35/3.
- **Hero 7 Bard** (woman in flowing blue/teal robes, teal hair in two looped tails, golden zither held in front): 30 / 1, move 2, range 1 (melee rules), 4 mana. Passive `chorus`: her basic attack also hits every other enemy next to her and heals every ally next to her by her damage. Three auras, each 2 mana; at level 1 starting one uses her action, from level 2 they are free (`freeAt`). They go off one turn after she starts them (`G.turn` counts every side's turn; `bardAuras` runs at her side's turn start). Healing Aura (`u.healAura`, toggle, Use/Stop): from her next turn on, each of her turns it takes 2 mana and heals allies within 1 (herself too) by 1; it switches off when mana runs out. Speed Aura (`u.pend`): next turn, allies within 1 get +1 move for that turn (`u.fast`). Silencing Aura: next turn, every unit within 1 (allies too at levels 1-2) can't use active skills until the next turn of her side (`u.silencedTo`; `hasSkill` returns false for active cards while silenced). Aura rings under her use the TTS token colours: green heal, blue speed, purple silence. Upgrade stats 30/1, 35/1, 35/2, 40/2, 50/2 or 35/3.
- **Hero 8 Sir Knight** (mounted knight in white plate with blue trim, plumed helm, gold cloak, blue-and-white barded horse, long striped lance; `quad: true` for horse legs): 45 / 2, **move 4**, melee, 4 mana. Passive `pierce`: a basic attack also hits the enemy standing straight behind the target (`land`), +1 from Long Lance (passive, 1,1,2,2,3). Charge 4 mana (`target: 'tile'`, `chargeLine`, `charge`): a straight hex line up to 3 (3,4,4,5,6), all tiles before the end empty; ending on an empty tile just moves him, ending on an enemy stops him in front of it for 4 (4,4,6,6,8) damage + stun. Item Usage For My Lance (1 mana): sacrifice a trinket to double the next attack; shown but disabled (`kind: 'items'`) until there is an inventory. Upgrade stats 45/2, 60/2, 60/3, 75/3, 75/4 or 90/3.
- **Hero 9 Aulmer** (crouching hooded assassin: purple bodysuit, dark steel plates, blue-violet hood, rust-red cloak strips ending in steel blades, a long blade in his right hand only, left hand open): 25 / 4, move 2, melee, 4 mana. Passive `reaper`: a kill gives mana up to max: +1, +2 for a stun-immune unit, +3 for a hero (`hurt(t, dmg, by)` → `killedBy`). Agile Fucker (his card name, passive): a kill gives him a whole new turn (no mana regen; levels 2+ add move 1,1,2,3). Feel My Blade 4 mana: an enemy within 5, teleports next to it (`bladeSpot`) and deals 6 (6..10) + stun. Can't Escape My Blade (passive): an enemy next to him that starts walking takes 2 (2,4,6,8,10) first (in `walk`). The side AI keeps playing a unit while it gets new turns (Berserker, Aulmer). Upgrade stats 25/4, 25/5, 30/5, 30/6, 30/7 or 35/6.
- **Hero 10 Arnold** (black-and-gold armour, spiked black helm with bat-wing fins, gold horned pauldrons, black cloak; the owner wants the huge greatsword held **two-handed** like a warrior, not one-handed as in TTS): 45 / 4, move 2, melee, 4 mana. Passive `glass`: double damage from ranged basic attacks. Duelist Advance 4 mana: until his next turn, every attack he takes after the first is reduced by 1 (1..5) (`u.duelTo`, `u.duelHits`). Parry 4 mana (4,4,3,3,2): the next melee attack on him does nothing and stuns the attacker (`u.parry`, drawn as the yellow U-turn arrow token from TTS). Anger (passive): each melee attack he receives adds +1 to his next attack, up to 1 (1..5) (`u.anger`, in `dmgOf`, spent in `strike`). All handled in `land()`. Upgrade stats 45/4, 60/4, 60/5, 75/5, 75/6 or 90/5.
- **Hero 11 Archer** (woman in silver plate with blue trim, white ponytail, brown quiver, curved golden recurve bow drawn with both hands and aimed where she faces, arrow nocked): 25 / 2, move 2, **ranged 5** (arrow), 4 mana. Passive `archdice` (Archer's dice, d6 rolled on each basic attack; assumed 2 faces each until the owner confirms): arrow = normal, knee = hit + stun, head = double damage. Arrow Rain (`target: 'tiles'`, `pick` 1-4 mana, 1 tile per mana): red crosshair tokens (`G.marks`) on distinct tiles within 5; at the start of her next turn (`rainFalls`) whoever stands there takes 1 (allies too). Back Flip 4 mana (4,4,3,3,2): jump 2 (2,3,3,4,4) tiles straight away from an adjacent enemy (`flipSpot`) and stun it. Pushing Arrow 4 mana, free (no action): straight clear line within 5, 3 damage, pushes 1 (1..5) tile; a unit behind = both stunned, a wall stops it. Upgrade stats 25/2, 35/2, 35/3, 45/3, 45/4 or 55/3.
- **Hero 12 Vampire Countess** (floating pale woman in a red gown with green gems, silver spiked high collar, huge tattered teal bat wings): 20 / 1, move 2, **ranged 5** (blood shot), no mana: she uses **blood orbs** (`orbs: 6`, `u.blood`, starts with 3 filled; drawn as 6 big floating balls hovering above her head (health bar raised over them), red = filled, glassy = empty). Lifesteal (`lifesteal`, in `land()`): her basic attacks heal her by the damage dealt, not from undead or robots (`undead: true` on every placeholder monster). Have Some Blood (0, `orbs: true`, pick 1-6 orbs): an enemy within 5, 1 orb = 1 (1..5) damage. Blood Bath (0, pick 1-6 orbs): herself or an ally within 5, 1 orb = 1 (1..5) hp. Sucking (passive): each basic attack rolls d10, 1-6 (..1-9, level 5 always) fills one orb. Both orb skills use her action. Upgrade stats 20/1, 30/1, 30/2, 40/2, 40/3 or 50/2.
- **Hero 13 Mori** (pale sorceress: long purple gown with gold rings, dark green corset, bare shoulders, long dark hair, two tall magenta feather crests, small magenta/black feathered wings, a long black feather train on the floor, hands raised casting): 20 / 2, move 2, **ranged 5** (dark bolt), 4 mana. Her TTS tile textures are in `dungeon/tex/` (universal = unused for now, illusion, rooted, poison, glow; drawn with `texTile`, labels in a pass over the units). Passive `illusioncopy` = active button Illusion Copy (0, uses her action): a copy of herself or an ally within 1 of her, on the empty tile next to the original nearest the enemies (`illusionSpot`, `illusionType` makes a `ill_<type>` TYPE: 1 HP, the original's basic attack, move and range, no skills/passives), purple ghost on the illusion texture; one copy of hers at a time (`x.madeBy`), it acts from the next turn. Glow (0, free): every unit she kills drops a glow token (`G.glows`); she gathers one by walking over it (`u.glow`); at 11 she can give herself or an ally within 5 +1 damage for good (`u.glowAtk` in `dmgOf`). Dark Poison 3 mana (`G.poison`, `poisonTick`): a tile within 5 and the ring around it, 5 of her side's turns; a unit standing in it takes 1 at the start of its side's turn (friends too). Curse of Order 2 mana: an enemy within 5, 1 damage + rooted for its next 3 turns (`rootLeft` → `rooted`, `canMove` false). Upgrade stats 20/2, 25/2, 25/3, 30/3, 30/4 or 35/3.
- **Hero 14 Healer** (floating tan-skinned woman, long white hair falling down her back (the owner did NOT want the TTS upward hair), silver circlet with a blue gem, white-and-gold top and short skirt with blue gems, long white gloves, white sashes, white greaves, bare feet, one knee raised, blue crystal staff with curling prongs in her left hand): 20 / 2 (heal), move 2, **ranged 5**, 4 mana. Her basic action heals instead of attacking (`healer: true`): clicking a hurt ally (or herself) in range heals by her damage (`healShot`); she can't attack enemies. Every heal of hers goes through `healBy` (Heal Boost roll, then the golden healing circle with rising light, `HEALFX`). Passive `pluses`: a direct hit (`land`) gives her +1 with 50% chance, max 10 (`u.plus`, green + token by her health bar). Heal (`hheal`, the Mage owns `heal`) 1 mana: herself or an ally within 5 for 2 (2,3, then 3 per x). Heal Boost For Future 4 mana: the next heal gets +1 (1..5) with 70% (70,60,50,40,30) chance (`u.boost`). Back To Healing (0, free, `orbs: true, res: 'plus'`, pick 1-10 +): herself or an ally within 5, 1 (1..5) hp per +. Upgrade stats 20/2, 25/2, 25/3, 30/3, 30/4 or 35/3.
- **Hero 15 Luna** (elf lady: pointed ears, silver hair up with a tall bun and a long ponytail, dark navy tiara with a blue gem, slate bodice with white ruffled neckline and cuffs, puffed shoulders, wide royal-blue gown with a dark front panel and white scrolls, silver staff with a feathered head and blue tassels in her right hand): 20 / 2, move 2, **ranged 5** (bolt), 4 mana. Passive `choice` (`healer: 'both'`): her basic action attacks an enemy or heals a hurt ally/herself by her damage (`healShot`). Focused Heal (0) / Powerful Focused Heal (4 mana): only if she hasn't moved; pick herself or an ally within 5, she concentrates this turn (`u.focus`, a big green sphere over her, like the TTS Concentrating Magic token) and the heal of 4 / 7 lands at the start of her next turn (`startSide`). Heaven For Everyone (4 mana, the card says "Bedel" = cost): every hurt unit of her side, minions and illusions too, +1, no range. All three use her action. Upgrade stats 20/2, 25/2, 25/3, 30/3, 30/4 or 35/3.
- **Stun** (`stun(x)`, `u.stun` → `u.stunNow`): a stunned unit loses its next turn (no move, no attack); stunned during its own turn it also stops at once. The Iron giant is immune.
- No Medieval City Wars heroes in this game. He gives his tabletop heroes one at a time, then the enemies; only after that come the town, money, dungeons, enemies, loot and multiplayer. Monsters are placeholders until then. Monster AI attacks whatever enemy is closest.
- Live: https://twiceswords.github.io/medieval-cities/dungeon/ . Version label `vX.XX-preview` in `#ver`. **Current dungeon version: v0.23.**
- `dungeon/pc/`: `make-shortcut.bat` (one file, also linked in the game's test panel: makes a desktop + Start menu shortcut that opens Edge `--app` with its own profile in `%LOCALAPPDATA%\MY_Dungeon_Run` and GPU flags for that window only) and `play.bat` (opens the same window directly). The old city-game bat on his PC was not seen yet (no PC connected).
- Test hook: `window.__dr` (G, clickTile, endSide, useSkillButton, select, hurt, byId, view…).

## Layout
- `next/index.html` is the whole game in one file (about 7,100 lines, about 780 KB): rules, AI, online co-op, UI, both renderers. There is no build step.
  - Search `// ---------- <section>` headers to find areas: lobby, battles from the campaign, AUTO RESOLVE, ops, mass orders, battle AI, campaign AI, Saving, Combat, Hero cards, Online, battle UI, Input, Touch, Start.
- `next/lib/`: Three.js r180 + GLTFLoader / SkeletonUtils / BufferGeometryUtils, loaded through an import map.
- `next/models/`: optional `.glb` unit models (`MODEL_FILES`, `MODEL_YAW`). See models/README.md.
- `next/vX.XX.html`: frozen old versions. `next/versions.json` is the in-game version picker list.
- `next/reset.html`: clears a stuck saved game (keeps a backup). `?reset` on index.html does the same.
- Live: https://twiceswords.github.io/medieval-cities/next/ — GitHub Pages deploys straight from `main` (about 1 minute).
- Branch `turkish-wip`: an old Turkish work branch. Turkish is now live in `I18N.tr`, so that branch is mostly superseded.

## Publish routine (every change)
1. Edit `next/index.html`. Use small Python scripts with exact-match `assert s.count(old)==1` replacements; the lines are very long.
   - **Beware:** a `//` comment inserted mid-line swallows the rest of the line.
2. Check: serve `next/` (`python3 -m http.server 8790`) and load it in Playwright (chromium, `--use-gl=swiftshader`) with no `pageerror`.
   - For syntax errors, extract the big `<script>` and run `esbuild`.
3. Freeze the previous version:
   `git show HEAD:next/index.html | sed "s/const SAVE_KEY = 'medieval-cities-3d-save-v1';/const SAVE_KEY = 'medieval-cities-3d-save-v1@<OLD>';/" > next/v<OLD>.html`
4. Bump: `sed -i 's/v<OLD>-preview/v<NEW>-preview/g' next/index.html`.
   - In `versions.json`, set `[0].label = "Latest (v<NEW>)"` and insert `{"file":"v<OLD>.html","label":"v<OLD>"}` at index 1.
5. Commit with the attribution lines, push, wait about 80 s, then `gh run list -L 1` must say success.
   - GitHub Pages sometimes returns 500/502: re-run it, or push an empty commit later.
- **Current version: v4.06.**

## Testing tricks
- Make a throwaway copy `next/_t.html` that exposes internals, then delete it before committing. Insert it before `  const troopMvTo = (to, a, me) =>`:
  `window.__t = { U: () => units, g: () => game, viewer, troop, engage, ... }`
- **Start a battle:**
  - put an enemy army next to yours, then `__t.engage(myArmy, enemy)`;
  - click "Stay out" / "Fight it out" in `.mbox`;
  - the phase becomes `place`, then press "Ready".
- **Fast-forward AI tests:** a virtual-clock shim (`?ff=1`) was used for long all-AI campaigns. Rebuild it if needed.
- **Phones:** Playwright device presets (Pixel 7, iPhone 13). Phones are forced to the 2D renderer with lighter drawing.

## Game overview (for orientation)
- **Turn-based hex game.** A campaign map has factions (Blue, Red, Green, Gold, Purple, Orange, Teal; 7 seats, White removed) plus the undead from the north, beyond the Wall.
- **Campaign:** cities, gold, buildings, roads and gold mines. Armies of up to 20 units (`MAX_TROOPS`).
- **Battles:** clashes open a hex battle board (placement phase, then the fight). They can also be auto resolved.
  - In battle, units can be mass-selected with a box, Ctrl+click, Shift+click (rectangle between two units) or double-click (by type).
- **Heroes and skill cards** (levels 1–5).
- **Modes:** Starting hero (free cards at full level), teams/co-op, Living vs Dead, god/test mode.
- **Settings:** battle fog, campaign fog, Crowded/Compact undead horde, player-vs-AI forced auto resolve, and others.
- **Online co-op:** host-authoritative ops through PeerJS/WebRTC (5-letter code). The owner chose to keep it this way (no offline/direct-code version).
- **Languages:** English + Turkish (`I18N.tr` dictionary near the top; `tr('text')`). Add Turkish for every new on-screen text.
- **Saves:** localStorage key `medieval-cities-3d-save-v1`, plus file save/load. A start-up guard shows an error screen with retry / start fresh instead of a blank page.

## Recent changes (v3.93 → v4.06)
- 3.93: stronger move-range drawing (made half as strong in 4.01).
- 3.94: Paladin Retribution stun now costs the attacker its next turn (`braceStun`).
- 3.95: starting-hero free cards at level 5.
- 3.96: disband units; give 1, some or all units to an adjacent own army (5 gold each, `TRANSFER_COST`; `troopModal`).
- 3.97: battle placement uses mass selection; formation right-click/drag; drop on your own unit swaps them.
- 3.98: AI with no city left (3-turn countdown, `f.lostAt`) goes desperate: every army storms a city or founds one.
- 3.99: Crowded undead setting back (`game.opts.crowdedUndead`): 6/2 skeletons ×5; the horde moves and strikes en masse at 3× speed.
- 4.00: White removed (7 seats).
- 4.02: Shift+click selection.
- 4.03: ballista range 6, HP 6.
- 4.04: start-up guard, broken-save backup, phone sprite-cache memory budget.
- 4.05/4.06: lobby setting `game.opts.forceAr`. When one player alone fights a non-undead AI, only the ⚡ Auto resolve button is offered (no Fight it out / Ready / Auto-fight). `forcedAr(b)`.

## AI summary (Easy / Medium / Hard per faction)
- **Medium+:**
  - enemy-type memory and counter recruiting; scouts; mine holders; guards on important cities;
  - roads; trebuchet-escort sieges; the lost-attack memory and the foot-vs-horse-archer rule;
  - fear of the undead beyond the Wall; avoiding the closing dark in undead battles;
  - trebuchet aim prediction; opportunity strikes on weaker adjacent armies.
- **Hard adds:**
  - in battle: dodging marks, focus fire, riders hunting shooters, rook-style ballistas, kiting;
  - in the campaign: retreating from 1.6× stronger armies, rallying armies, probing scouts, city intel.
- **All AIs:** the cornered rule, the late-game "nothing left to grab" rules, and desperate mode on the no-city countdown.
- **Not built yet:**
  - choke-point holding;
  - the stun-then-trebuchet combo;
  - long-run "sacrifice/calculate" logic;
  - probing cities by attacking them;
  - making Hard measurably beat Medium.
