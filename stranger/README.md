# The Immortal Stranger
## The First Wheel

A single-player first-person game about building an industrial household in a valley around 2500 BCE. People here trade in scoops of barley. The phone in your pocket can translate their words and show you designs from the future. The hard part is convincing someone to make the pieces.

### Running the game

On Windows, extract the entire game ZIP, open the extracted folder and run **The Immortal Stranger.exe**. Leave the PCK beside it. This is an unsigned independent build.

For the GitHub source download, extract the archive and import **stranger/project.godot** in Godot, wait for import and press F5. The project was built with Godot 4.7.2 Standard, GDScript and the Compatibility renderer. The old **game** folder belongs to Iron Front and has its own saves.

### Your first wheel

1. Choose New journey. Space skips the prologue. Press Tab, select the wheelbarrow and click Track project. A gold marker shows the next place to visit. Press M to set a different destination. Select Follow my project to restore automatic guidance.
2. Walk downhill along the road. Press E at three fallen branch piles to gather nine timber. Vesa, on the right as you enter the village, pays four barley for a rack repair. You can also take work in the fields without bringing materials.
3. Visit Aren opposite Vesa. Commission a wheel for two timber and two barley. Wait and collect it, or come back when it’s ready. Conversation screens pause the clock.
4. Make an axle and a frame at the public bench beside Aren. Assemble your wheelbarrow there. You have 24 more spaces even with the handles stowed. Return to Aren for optional high sides or a light running frame. Eda can fit a second wick to your oil lamp.
5. Try a lamp for night travel, a bag for carrying more goods, or ask Orun about the south yard. New projects can be tracked in any order. The workbench and larger trade menus scroll.
6. Raise your own workshop in three stages. At the river, develop a waterwheel and a powered saw. Complete the lantern road, visit Orun and choose between the timber rights and a council seat. Visit the west ridge gate with materials to commission the estate and power house. Enter the hall, take your seat and keep playing after the ending.

### Controls

| Key | Action |
| --- | --- |
| Mouse, WASD, Shift | Look, move and run |
| E | Gather, talk, work, leave a conversation |
| Tab, I, M | Research, pack, map |
| B, L | Show or stow the wheelbarrow, carry or put away the lamp |
| Esc | Close a panel or pause |
| F5, F9 | Manual save and load |
| F11 | Toggle fullscreen |
| North trail only | T for practice, F for a live duel, Q or right click to guard, Space or left click to strike, R to withdraw |

Time advances as you explore. Use the hearth to wait for dawn or nightfall. Mapped harvest spots replenish. Press I by a completed workshop to store goods. Choose a permanent expertise in your pack after four points of crafting practice. Taro pays less for repeated sales of the same material until the following day. Bren will gather on contract. Other villagers can accompany you on a one-hour collecting trip.

Trade, share meals and offer friendship. A close adult friend among Aren, Liri, Taro and Bren can become your spouse after you build a workshop. Starting a family requires the estate. A child advances time by one year. Family life is represented in dialogue and field notes.

A live duel makes a checkpoint before it starts and temporarily locks saving. Face the opponent and guard as the blow approaches. Counterattack while they are staggered. The first live victory grants a protective guard. Later fights can earn you more barley. Combat is optional.

### Saves and settings

Continue opens the newest manual save or autosave. A new game replaces only the autosave. The game saves major milestones, on exit during normal exploration and about every 90 seconds of play. Manual saves are separate. Windows saves are in %APPDATA%/Godot/app_userdata/The Immortal Stranger. Use Esc to lower graphical detail, adjust sound, toggle guidance or return to the south path if stuck.

### Scope and known limitations

This release tells one complete valley story. The map is fictional and the accelerated industrial development is speculative. Research contains nine curated projects. Manufacturing and electric power simplify historical and engineering constraints. People are illustrated camera-facing figures in a 3D landscape. They have limited routines and dialogue, and most village homes are exterior scenery. The great hall and courtyard are accessible. Family members have no separate life simulation. The final illustration shows an imagined future. There is no world map beyond the valley, army conquest, multiplayer or unrestricted invention editor. Actor positions outside the main stations reset on load. Low graphics settings are recommended if the outdoor scene runs slowly.

### Validation

Run from the stranger directory after import. The tests write separate temporary profiles and do not use the player save slots.

```
godot --headless --editor --quit
godot --headless -s tests/journey.gd
godot --headless -s tests/access.gd
godot --headless -s tests/frontier_test.gd
godot --headless -s tests/input.gd
godot --headless -s tests/screens.gd
```
