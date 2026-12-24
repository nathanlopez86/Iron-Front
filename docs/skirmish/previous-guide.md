# Archived guide to older builds

These instructions describe the previous menu and modes. See game/README.md for the current game.

# Iron Front • Crucible

Choose your army in **Forge**, open **Crucible**, then pick **Plan deployment** on one of three routes. Press **Enter** after positioning your troops. Each card combines an objective, enemy condition and immediate power. Hover over earlier picks to review them. Try Storm echo with Thunderhead for a repeated stunning strike.

Win five battles to earn a crown. In the finale concentrate on the Sovereign, whose escorts return. Keep Sprint ready for the barrage at half hull. A clear pays 8 extra alloy and 4 cores. Open **Power archive** after a clear to pin a discovered power for the first offer of future runs. You still have to choose its route.

Each faction remembers its own checkpoint. Defeat preserves earlier powers. Refit in Forge and retry. Choose difficulty before your first win. Higher tiers increase enemy hull and damage and pay extra alloy per victory.

# Iron Front • Long War

Choose **Battles → Long War**, set your deployment, then press **Enter**. Hold sectors A, B and C. Each controlled, uncontested sector pays one point per second. First to 300 wins. After seven minutes the higher score wins, with equal scores drawn. Losing all units without a queued replacement ends the battle immediately.

### Raids and sector bonuses

A gold star marks the bonus sector. Stand inside it with control and no enemy present when the 40-second countdown ends. You can bank the reward. Spend one bonus for a 20% wing repair and 60 local resources, or take 45 charge and upgrade your next two strikes to 65 damage. An enemy win pays them 50 supply. Contest the sector to deny both sides.

Each red depot generates 1.65 supply per second. Stay inside for three uncontested seconds to take 35 local resources, drain up to 35 enemy supply and shut it down for 36 seconds. Expect defenders to return. Hit both depots to interrupt regular enemy income. They can still spend saved supply or win a sector bonus.

### All battles

Select a squad, point at open ground and press D to sprint for 1.6 seconds. Sprint has a shared 16-second cooldown. Use it from inside an incoming bombardment during its final 1.5 seconds and get a survivor clear to gain 15 charge and 15 reserve. Esc cancels targeting. During a live rewarded battle it asks before retreating. P pauses for orders.

### Building an army in the field

Use the right-hand production panel to order a copy of any design you brought. The number beside each weapon is its cost in local resources, rounded up from 40% of its army points. Expensive designs take longer. Up to three orders can be queued, including the active build. Cancel last refunds its full cost. P pauses both combat and construction. Eight units can be fielded at once.

* **Vesper Foundry** — Select a fast unit and right click an ore circle. It hauls 25 ore per round trip until redirected. A second hauler increases income but takes another fighter off the line.
* **Thorn Communion** — Send a unit to a root pool. Keep it there for three uninterrupted seconds. Each occupied pool yields four biomass per second. Leaving or enemy intrusion breaks the roots.
* **Aurum Court** — Seize a sector to earn four tribute per second. Two uncontested sectors earn ten and three earn sixteen. Pressure on your sectors cuts your income.

Use Rally in the upper left to send new troops to a sector automatically, or keep them home. They inherit equipment and permanent chassis upgrades. Talents, relics, personal gear and service records stay with the original veterans. Recruits and unspent local resources expire after the battle. Victory pays campaign alloy, cores and veteran experience. After 12 seconds a fallen enemy can return only if its side can pay the unit price from supply. Dominion retains its original free return rules.

Long War doubles hull durability for both sides and spaces artillery strikes farther apart. The new models keep the existing animated rigs. Graphics performance on the target Windows laptop remains unmeasured.

For the Windows build extract the entire archive and start IronFront.exe. Keep IronFront.pck next to it.

For the source project, in Godot Project Manager choose Import, select game/project.godot and press F5 after import. The original web prototype remains at ../index.html.

## Contested Ground

In Salvage, Relay and Dominion, squads start on hold after deployment unless assigned to pursue objectives. Give movement orders or press Space to advance. Cache countdowns and enemy extraction rings appear on the field. The updated Aurum rigs retain live weapons and armor.

## Ashfall

Choose **Stride** or **Fire** in the Forge to audition the selected loadout. Click **Full mix** in Settings to cycle through Quiet (6 dB lower), Muted and Full mix. The setting is saved. Zoom with the wheel in a battle to inspect chipped masonry, metal wear and the wet causeway surface. Shadows can be switched off in the Forge.

The battlefield blends a fixed aerial image with normal detail and view-dependent highlights. Puddles and cracks are cosmetic. The destructible walls, units, salvage and combat effects are rendered live. The same underlying ground image appears across layouts. Character rigs remain stylized. Laptop GPU performance and Windows audio output need hardware testing.

To record an eight-second automated match excerpt from the game directory, run `godot --write-movie Front.avi --fixed-fps 24 -s tests/presentation.gd` with a display. This uses its own save file.

## Bloodlines & Relics

Choose **Bloodlines** in the top bar. Your original XP, talents, relics, medals and campaign remain in wings.cfg. Detailed service records start with the first completed battle on this build. They cannot reconstruct previous kills. Names, colors, new gear and appointments belong to the veteran across all saved wings. Army files still store the chassis build and crew.

### Service records

Pick a veteran, rename them, choose their trim and appoint a commander. One commander per faction gives 10% extra direct weapon damage to living allies within five meters, including the commander. Rotating that commander out leaves the wing without the bonus. Records count completed battles, wins, casualty-free survival, direct damage, direct kills and the most recent result. Defeat does not permanently kill veterans.

Three feats give permanent effects starting next deployment. Butcher requires ten direct kills and adds 6% weapon damage. Kingslayer requires the direct killing blow on a Warden and adds one armor penetration. Unbroken requires two victories at 25% health or lower while alive and adds 15 hull. Area damage, poison and orbital strikes do not count as direct kills.

### Fabricator and Research

Beat the Foundry for scrap, Thorn for biomass and Court for genes. A win pays three materials and a defeat or draw pays one. Up to two captured caches each add one. Click the reward strip in the report to open Bloodlines. Crafting spends materials and equips the item immediately. Each of nine recipes produces a single transferable item. Taking an item removes it from its previous bearer. A veteran can wear one weapon upgrade, one armor upgrade and one legendary upgrade in addition to a veteran relic. Equipment changes the visible attachments in the Forge and combat.

Every completed deployment pays two insight for a win or one otherwise, to the deployed faction. Each faction has a four-node tree. Learn I and II in order, then choose either final branch. Buy both to switch freely. Only one final branch applies at once.

### Boss hunts

Choose Boss hunts, pick a rival and kill them within three minutes. The first victory unlocks a blueprint. Each win pays seven matching materials, enough to craft the legendary item for six. Defeat or a draw adds one enemy armor up to three. Victory clears the armor bonus and adds 25 hull in subsequent hunts up to 150. Choose your target by the gear you want.

| Rival | At half hull | Exclusive recipe |
|---|---|---|
| Iron Choir | Bombards all survivors | Thunder heart stuns every fourth weapon hit |
| Mother Rot | Poisons the wing and restores 70 hull | Carrion seed heals living allies on direct kills |
| Ash Prince | Shields and accelerates escorts | Crown of ash doubles weapon damage below 30% enemy hull |

### Last Watch and practice

From Boss hunts, choose **Last watch**. Eliminate the wave to extract with victory or continue. Survivors regain 30% hull and the wing gains 40 charge. Attacks alternate west and east. Foes gain 18 hull and 10% weapon damage per wave. Cleared waves grant one alloy and one material each plus one core per pair, even on a final defeat. Faction records update at the report. Leaving via Forge or closing mid-battle skips the report. There is no mid-run save. Practice runs one elimination against the standard or selected free-battle opponent. No career results are awarded.

This milestone uses the existing squad-scale battlefields and procedural base rigs. Rivals have custom armor and scripted phases. The strategy layer remains regional. Multiplayer, large army battles, permadeath, permanent injuries, autonomous planetary factions, an explorable headquarters and a full graphics and sound replacement remain future work.

## The Marches

Select **Battles → Marches**. Each new region draws six combinations of mission, opponent and battlefield condition. Each of the three factions holds two sites. Cover layouts vary on the existing terrain. Your profile saves the region, conquests and unlocks between fights. Refit or change factions freely. The original campaign and Rift keep their own progress.

Choose one of three outposts. Select **Plan assault** and pick a bonus objective during deployment. Win an outpost to open its supply line. Take the second site on that route to disable one defense in the capital. A loss leaves conquered territory intact. There is no mid-battle save.

| Route | Effect on the Citadel |
|---|---|
| Kilns → Plate mill | Removes four bonus armor from every defender |
| Viaduct → Barracks | Stops escorts from returning after 12 seconds. Removes the Warden's 50% reduction to weapon damage while any escort lives |
| Listening post → Gun pits | Silences the six-second artillery barrage |

The Citadel opens after the first cut. **Regicide** ends when you kill the Warden, even if escorts survive. Keep at least one veteran alive and finish before the 180-second clock expires. Capturing the capital immediately closes the region. The next region rotates the ruling faction and gives enemies five more hull per region, capped at 40 bonus hull. The faction taking the capital earns the crown on your record.

### Seals and the Field Manual

Outposts pay one seal, supply lines two and capitals four plus four per active defense. The fastest route pays 12 seals at the Citadel itself. Marches bonus objectives award one extra core and one extra seal on victory. They do not add to the original 39 medals. Each victory also pays the listed alloy and cores, and your veterans earn normal XP.

Use **Field Manual** to buy a permanent tactic. All three factions share purchases and each can equip one tactic independently, across all modes. Switch or remove tactics for free. Second wind helps fragile wings survive. Entrench rewards holding cover. Chain reaction damages enemies near direct kills. Aftershock rewards signature use. Blood price and Long watch trade hull or speed for specialized attacks.

For a single Marches battle, cycle **No support** in deployment. The options depend on your balance and enemy defenses. Interceptors cancel the first two barrages for two seals. Siege shells raise the first two strikes from 39 to 65 base damage for two seals. Vanguard fills your reserve for three seals. Charges apply when combat starts, even if you retreat. No support is selected by default.

## Aurum Court

The Court breeds its heirs in gravity vaults, reinforcing their bones with mineral lattices and grafting a second adrenal gland beneath the heart. A noble inherits a name only after killing the previous bearer. Rectors carry the names of dead rivals engraved inside their crowns.

Click the faction name beneath Iron Front until Aurum Court appears. The four-person starter retinue costs 572 points. Choose two gene splices with the spare 28 points. Each costs 12. The Court has eight veterans with separate XP and equipment. You can also face the Court by changing Free battle foe on the War Map before selecting a free battle. This opponent setting lasts for the session.

- Select Iria (2) and press X within 9 m. Blood writ exposes the nearest enemy for five seconds and deals 14 damage, rising to 45 below 35% health. Harriers gain three seconds of Surge on a direct kill.
- Focus Ors and Lyss on the exposed target. Nailcaster hits extend existing exposure by 0.4 seconds up to six seconds. Judgment bows deal 40% extra damage against exposed foes.
- Send Vey (1) into a group and press X. Kneel stuns enemies within 5 m for 1.5 seconds and grants a three-second barrier. Land Strike during the stun for extra damage.
- Goreblades deal 60% more damage below 35% enemy health. A Rector's direct kill restores 20 health to the Rector and each living ally within 6 m. Keep the retinue close enough to benefit and scatter when artillery targets the group.

## The Rift

Choose **Battles → Rift** and plan your deployment. This optional expedition reuses three campaign battlefields. Campaign progress stays separate. Your regular XP, cache alloy, victory pay and medals carry back to the same career.

1. **Ash landing** — Secure three caches under artillery. Try sending one veteran to each nearby cache and the rest to the center. Keep moving when the red circles appear.
2. **The crossing** — Hold the moving relay for 30 seconds. Press F to direct your selection to the current relay.
3. **The heart engine** — Destroy the healer and isolate the Warden. At half hull it marks every surviving ally for bombardment. Move immediately or use a barrier.

After each win, use the Rift button to bank the bonus or choose a kit for the next fight. Extract after one win for 3 alloy and 1 core or after two for 7 alloy and 3 cores. Three wins automatically bank 13 alloy and 6 cores and permanently unlock **Riftbreaker** in War Map → Medals. These are alternative totals. Each stage has three medals.

Survivors regain 25 percentage points of hull between battles with a minimum of 40%. Damage follows each veteran across refits. Replacements enter at 60%. Field hospital adds 35 percentage points. Siege rounds trade 12% speed for 28% more weapon damage. Phase drive adds 35% speed and 2 range. The selected kit lasts one battle.

The checkpoint saves between battles. Return to the Forge, upgrade, play other modes or close the game. Starting combat consumes that checkpoint. Defeat, a draw, retreat, a crash or quitting during combat costs the bonus haul. There is no mid-battle save.

## Tactical controls

- Hover over enemies to inspect weapon range, hull, armor, effects and a counter tip.
- Right click terrain to move and hold. Ctrl + right click to attack-move. Units stop to fire in range and resume when clear.
- Shift + right click terrain appends up to 12 more destinations. They inherit the first move’s behavior. Issue orders while paused with P. H, Space, focus fire or a fresh move cancels the route.
- The minimap shows cover, hazards, objectives, troops, camera bounds and selected routes. Gold routes use attack-move. Lines connect orders, while units path around cover. Left click to zoom and center. Right click to issue moves. Click Strike then left click the map to aim. M hides or restores it.

## Destruction and graphic content

Graphic fantasy violence is enabled by default. Use **Blood and gore** in Settings to disable blood spray, pools, trails and biological dismemberment. Your preference is saved. Explosions and mechanical wreckage remain visible. Iron Front has no official age rating.

Watch for smoke from damaged machines and blood trails from moving creatures below 38% health. Aim **E / Strike** within 2.1 map units of a cover tower’s center to collapse it. Enemy barrages can do this too. Units recalculate paths through the breach and the rubble provides no cover. Towers return for the next battle. The oldest cosmetic marks and remains retire as the battlefield fills up.


## First battle in Dominion

1. Open **Battles → War Map → Dominion** to try the new mode. Choose Deploy Wing. The battlefield opens with the clock stopped. Pick a bonus objective, choose Split flanks or select veterans and right click in the blue deployment zone. Press Enter to begin.
2. Press P to pause while issuing orders. Press Tab for half speed. Drag a selection box, use the numbered cards or press 1–8. Shift adds units. Ctrl + Z, C or V stores a selection. Press that letter alone to recall it.
3. Send units to different circles. A friendly site earns one point per second until challenged. It stays yours if you leave. A lone veteran captures a neutral sector in 2.5 seconds and extra troops speed this up. Dead units return to their starting positions after about nine seconds. The first side to 60 wins. At 180 seconds the higher score wins.
4. Select one veteran and press X inside its ability range. Send allies around opposite sides of the same foe. Direct hits from directions more than 84 degrees apart within 2.4 seconds earn 35% bonus damage. Exposure adds 45% and stacks with crossfire. A hit counts once toward the Break their line objective even if it triggers both bonuses.
5. Watch for hunter warnings. T rescues one selected ally at or below 45% hull once per battle. It clears venom and stun, restores 32% of maximum hull and adds three seconds of protection.

| Chassis | X ability | Cooldown |
| --- | --- | --- |
| Kestrel | Expose nearest foe within 12 for six seconds | 13 s |
| Bastion | Stun nearby enemies for two seconds and inflict 18 damage | 18 s |
| Briar | Stun and expose the nearest enemy within seven for two seconds | 11 s |
| Bloom | Poison nearby foes for eight seconds and deal 12 immediate damage | 17 s |
| Harrier | Blood writ marks and wounds the nearest foe | 12 s |
| Rector | Kneel stuns nearby foes and grants a barrier | 18 s |
| Halo | Restore up to 28 hull to each ally within six | 20 s |

Hit a stunned target with E to increase strike damage by 50%. Earn reserve from abilities, coordinated attacks, direct kills, objectives and blocking artillery. At 100 reserve you can use one of two wing orders per battle. G reinforces living allies with 25% repair and three seconds of protection. B resets signature cooldowns and grants six seconds of Surge.

Win while meeting your selected objective to collect an extra core and a medal. No casualties requires zero losses even in Dominion. Blitz requires a win within 35 seconds. Break their line requires six exposure or crossfire hits. Medals are unique per objective per mission or free battle. Repeated successes still pay the bonus core. On the War Map open Medals to choose starting orders unlocked at one, three and six medals. These sidegrades offer speed, command energy or reserve in exchange for a drawback.

## Your first campaign

1. New profiles start with two alloy. Click Hull below the model to reinforce every unit of its type, or save it for later. Your existing balance carries forward.
2. Pick a fast Kestrel or Briar. Click Orders until it says Secure objectives. Put another ranged unit on Skirmish so it retreats between shots. Switch between individual units in battle using 1–8.
3. Open Battles → War Map to inspect the six operations, rewards and wing doctrines. Select the front operation and deploy. A victory advances the campaign. Cleared missions can be replayed. After the Black Gate a tougher cycle starts, with enemy health increases capped at 70.
4. Finish the sortie for the report. Defeats and draws grant 1 alloy and at least 15 XP per deployed veteran. Wins grant at least 30 XP and the listed payout. Survivors earn 5 extra XP. Damage and caches also earn XP. Leaving early via Esc keeps secured cache alloy but forfeits the report rewards.
5. Click Veterans. The first victory reaches level 2. Spend one point per level on up to three different skills, two ranks each. Rank effects stack, with Last Stand applying its damage reduction multiplicatively. Reset training for free. Rotate reserve to bring in another veteran. Your 24 veterans keep their progress when changing equipment.
6. Spend your first core on Furnace Heart for more damage at the cost of durability. Relics can move between veterans for free. Crafting permanently unlocks a single copy. Equip up to one per veteran. Each faction maintains its own veteran assignments.

The active valid roster saves on deployment, campaign or armory entry and upgrades. Save manually before closing to keep last-minute edits. The three army files also store crew assignments. Veteran gear, training, orders, chassis research and doctrine are shared career state. A manual order takes precedence over veteran behavior. Press Space to resume autonomous behavior.

## Salvage

Click the faction button below the title to switch armies. Each keeps its unsaved draft during the session. Click equipment to compare options and select any row to equip it. Right click to cycle back. The seventh specialization in each faction heals one nearby wounded ally. Every nonstandard specialization costs 12 points. Stat previews show direct base damage before armor, poison, splash or conditional bonuses.

Salvage opens the campaign. Pause with P, select one fast unit and right click the upper left gold circle. Send a second unit to the lower left and your remaining forces to the center. Unpause. Hold each cache for two cumulative seconds with no enemy inside. Each pays one alloy immediately, even if you later lose or retreat. First to three wins. The center unlocks after 18 seconds. Red rings mark hostile raids. Enter the ring to freeze their 10-second countdown. Clear enemies to drain their progress. If time expires before you extract three, you lose.

In the forge, select a chassis and spend 2, 3 or 4 alloy per rank below its preview. Each of three tracks has three ranks. Each rank grants all units of that chassis 10 hull, 5% base hit damage or 6% of unmodified movement speed. Upgrades apply to saved armies too. Purchases are permanent. Wins, alloy and research persist locally in user://wings.cfg.

The Thorn Communion trades direct fire for poison, acid splash and life drain. Its Siphon specialization recovers additional health. The Foundry Capacitor converts direct hits into command charge. The command abilities below are shared across factions.

## First sortie
Choose a wing member on the left and click a part on the right to compare options. Drag the preview to turn it and scroll to zoom. Spend up to 600 points on one to eight units. Save explicitly in one of three local files. Use War Map to launch free battles.

Try ceramic Bastions up front to absorb repeater volleys. Sun lances bypass ceramic plating. Talons bypass some armor and ignore cover at melee range. Thorn Communion melee units recover 12% of damage dealt. Overdrive reduces weapon cooldown by 26%.

Units in objective modes hold on deployment unless given objective orders. Pause with P and issue orders while paused. Left click selects, Shift adds and A selects all. Right click terrain to move and hold or an enemy to focus fire. Formation toggles spacing for future moves. H holds position and Space resumes autonomous combat. Esc abandons the sortie.

Amber health bars indicate cover near ruins. Incoming hits beyond three units deal 35% less damage there. In Relay, occupy the gold circle uncontested for 30 cumulative seconds. Arena requires elimination. At 180 seconds the higher relay time wins and ties draw. Wins persist locally and change the final enemy’s weapon and add plating after the first win.

## Chassis and command abilities
Choose Idle, Stride or Fire under the model. The Kestrel hits 50% harder on its first shot within a second of movement. Bastion reduces direct weapon damage by 22% on hold. Halo repairs nearby allies for 1.6 hull per second within 4.5 m. Watch for six-legged Briars and floating Blooms that regenerate 0.8 hull per second.

Zoom with the wheel and drag with the middle button to pan. F orders selected units to the current relay, which shifts every 14 seconds. Units hold on arrival. Use Space to resume pursuit. A red circle marks an enemy barrage. Leave before it lands or use Barrier.

| Key | Charge | Effect |
| --- | --- | --- |
| Q | 35 | Barrier reduces incoming damage by 75% for 4 seconds on selected units. |
| E | 45 | Strike at the cursor hits enemies for 39 after 1.25 seconds. The HUD button lets you aim with left click and cancel with right click. |
| R | 30 | Surge increases speed by 60% and cooldown recovery by 85% for 5 seconds on selected units. |

Charge starts at 60 and recovers 3.4 per second up to 100. Try sending the Bastions to the ring, then striking the cluster of Briars as they converge. Keep Halo close enough to repair the front line.

## Validation and limits
From game/ run these commands with Godot on PATH.

    godot --headless --editor --quit
    godot --headless -s tests/sim.gd
    godot --headless -s tests/play.gd
    godot --headless -s tests/rigs.gd
    godot --headless -s tests/tactics.gd
    godot --headless -s tests/salvage.gd
    godot --headless -s tests/war.gd
    godot --headless -s tests/agency.gd
    godot --headless -s tests/command.gd
    godot --headless -s tests/legacy.gd
    godot --headless -s tests/bloodlines.gd
    godot --headless -s tests/hunts.gd
    godot --headless -s tests/marches.gd
    godot --headless -s tests/manual.gd
    godot --headless -s tests/siege.gd
    godot --headless -s tests/court.gd
    godot --headless -s tests/rift.gd
    godot --headless -s tests/expedition.gd
    godot --headless -s tests/destruction.gd
    godot --headless -s tests/field.gd
    godot -s tests/field.gd -- --shots
    godot -s tests/render.gd

Linux Godot 4.7.2 with headless tests and software OpenGL screenshots. Each of the last two commands requires a display and writes screenshots under user://. Check output for script errors. The scene test drives methods directly and uses user://qa-wings.cfg. Windows 4.8 import, physical input, sound quality and 1080p performance need testing.

Dominion adds its own layout. The campaign uses four obstacle layouts on one terrain set, three playable houses and an AI opponent. Units can overlap, shots resolve immediately and pass through ruins, and AI uses simple range and health priorities. Procedural legs can slide on turns and attacks still resolve before the recoil or swipe finishes. Pause stops simulation but cosmetic tweens can finish. Difficulty and weapon balance need playtesting. The campaign follows a fixed sequence. Thorn armies outperformed Foundry armies in scripted tests. The art remains stylized. Shadows are the only quality toggle.

Equipment and stats live in scripts/forge.gd, simulation in arena.gd, procedural geometry in art.gd and rig.gd and scene control in front.gd. See CREDITS.md for the included third-party assets.
