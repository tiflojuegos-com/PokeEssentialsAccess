# Settings

This page lists every setting of the mod's configuration menu: its key in `settings.ini`, its default, the values it
takes and its effect, by the screen that lists it. To declare a new setting, follow
[Add a setting](../guides/add-a-setting.md).

## The settings file

- Location: `settings.ini` in the data folder (`PokeAccess::Settings::FILE`), normally `accessibility/data`
  ([Diagnostics](../architecture/diagnostics.md)).
- Format: one `key=value` per line, read by `PokeAccess::KVFile`. Blank lines and lines that start with `#` are
  skipped, a line is split at its first `=`, key and value are stripped, and a UTF-8 byte order mark is dropped.
- Contents, in this order: two comment lines, every setting in declaration order, a comment, a `bind_<button>=<code>`
  line for each remapped button sorted by name, and a `key_<action>=<code>` line for each mod key moved off its
  default. The codes are Windows virtual-key codes ([Keys](keys.md)).
- Reading: `Settings.apply` runs once, at the end of the boot, after the game's profile. A value in the file overrides
  the default and a profile's `config(:key, value)`.
- Values: a number is an integer clamped to its kind's bounds; a flag is `true` or `false`; a list value is one of the
  names its setting lists below. A line with an unknown key, or with a value its kind does not take, is dropped, and
  the setting keeps its value.
- Writing: at boot, whenever the file differs from the settings as they stand, which creates a missing file and
  removes dropped lines; when the menu closes; after Reset to defaults; when Ctrl+M steps `hide_unreachable`; when a
  verbosity scheme is put in use; and when the remap screen changes a binding.
- Every setting is written, so a new default reaches only a file that does not hold the key yet.
- `KVFile.write` writes the file, and those of the tags, marks, map names and verbosity schemes, into a copy beside it
  (`<file>.tmp`) that takes its place once whole, so a cut half way leaves the file as it was. Where another program
  holds the file open, it is written over from that copy, kept as `<file>.new` until the write ends; if it is cut, the
  next read takes the `.new`. A file that cannot be written stays as it was, and the menu says the settings are not
  saved. One that exists and could not be read at boot is not written during that session.
- Two comment lines of each of these files are the mod's own: `# guardado: <n>`, the number of the save, one more than
  the last one seen in the file, and `# fin`, the last line. The exported copies have neither.
- Each write reads the file again first and joins what another copy of the game or an editor changed in it since
  (`KVSync#join`), part by part: a setting, a binding, a mark, a map name, a scheme, and a tag's name, category and
  hiding apart. A part changed here since the last write is written as it stands here. Any other is taken as the file
  holds it, so the last change wins, whichever copy made it, except in two cases:
  - The file's number is lower than that of the save where this session changed the part: an editor wrote back a text
    it had opened before, and the part stays as saved here.
  - The file has no `# fin`: it was cut short, and nothing it lacks is taken as deleted. A file of version 0.11.0 or
    earlier has no `# fin` either, until its first save.
- `Settings.write` checks each value of the file as at load, and counts a reset as a change of all it puts back. The
  session goes on with its own values: those of the file apply at the next start. Of two bindings on one key, the one
  just given it here stays. A `verbosity` scheme the mod does not know is kept while `verbosity.txt` cannot be read.
- Where the tags, marks, map names or schemes cannot be written, `Dictionary#outcome` says so in place of the usual
  line, and the change goes with the next write.

## Value kinds

| Kind | Values | Step | Unit said |
|---|---|---|---|
| `:flag` | `true`, `false` | Flips | On or off (`val_on`, `val_off`) |
| `:vol` | 0 to 100 | 10 | None |
| `:tone` | 0 to 100 | 5 | None |
| `:tiles` | 1 to 20 | 1 | `tiles_unit` |
| `:sonar` | 1 to 30 | 1 | `tiles_unit` |
| `:astar` | 1000 to 10000 | 500 | None |
| `:ms` | 2 to 40 | 2 | `ms_unit` |
| `:gdist` | 1 to 6 | 1 | `tiles_unit` |
| `:reach` | 32 to 1024 | 32 | `tiles_unit` |
| `:desk` | 0 to 3 | 1 | `tiles_unit` |
| `:msgs` | 100 to 2000 | 100 | `msgs_unit` |
| `:hpacl` | 6 to 20 | 2 | `tiles_unit` |
| `:nmaps` | 8 to 64 | 8 | `maps_unit` |
| `:slice` | 1 to 20 | 1 | `ms_unit` |
| `:pitch` | 50 to 150 | 5 | `percent_unit` |

A list kind (`Config::LISTS`) steps through its values in order and wraps at both ends; a value the list does not hold
steps on from the default. Left and right step the focused row, confirm steps it as right does, the info key says its
help and Ctrl with the info key says the row and its help together. A volume or pitch row that has a sample plays
it after each step.

## Visibility

A row shows only while its conditions hold; a hidden setting keeps its value and its line in the file.

- `:show_if` names another setting and one or more values. The row shows while that setting holds one of them and
  its own row shows.
- `:needs` names capabilities. The only one is `:positional`: the positional engine's library is there and, once
  booting was tried, it booted (`Sound::Pa3d.positional?`).
- A screen that would list no row is left out of its parent's list.

The tables below use four conditions:

| Condition | Rule |
|---|---|
| Sonar | `sound_nav` is `full` and the positional engine is up |
| Navigation on | `sound_nav` is `basic` or `full` |
| Navigation full | `sound_nav` is `full` |
| Navigation and engine | `sound_nav` is `basic` or `full` and the positional engine is up |

## Menu screens

The `:config` key (O by default, [Keys](keys.md)) opens the menu, on the map only. The top screen lists General
options, Navigation and pathfinder options, Audio options, Sound glossary, Personalization, Remap game controls,
Debugging and Reset to defaults.

| Screen | Group | Opened from |
|---|---|---|
| General options | `:general` | Top screen |
| Navigation and pathfinder options | `:pathfinder` | Top screen |
| Advanced navigation | `:pathfinder_adv` | Navigation and pathfinder options |
| Audio options | `:audio` | Top screen |
| Sounds on | `:audio3d_on` | Audio options |
| Volumes | `:audio3d_vol` | Audio options |
| Frequencies | `:audio3d_freq` | Audio options |
| Pitch | `:audio3d_tone` | Audio options |
| Walls and occlusion | `:audio3d_walls` | Audio options |
| Advanced positional audio | `:audio3d_adv` | Audio options |
| Verbosity | `:verbosity` | Personalization |
| Debugging | `:debug` | Top screen |

A game profile may add its own settings to any of these screens, or a screen of its own after Audio options
(`setting` and `settings_menu` in the [profile DSL](profile-dsl.md#settings-and-names)); Infinite Fusion's is listed
under its name.

Reset to defaults asks for a second press, then puts every setting except `language` back to its default and writes
the file. The key bindings stay; the remap screen has its own reset. The Sound glossary, the dictionaries of
Personalization and the remap screen hold no settings.

## General options

| Key | Default | Values | Effect |
|---|---|---|---|
| `language` | `auto` | `auto`, or a code with a file in `lang/` | The language the mod speaks |
| `auto_detect` | `true` | Flag | Reads list windows that are no command window and have no reader of their own from their option list |
| `read_help` | `true` | Flag | Says the description a menu shows for the focused option |
| `dialogue_pages` | `false` | Flag | Reads the message box page by page instead of whole messages |
| `history_size` | `300` | `:msgs` | Lines the message history keeps |

- `language`: `auto` takes the first language with a file among the system's, its shipped neighbour (Catalan to
  Spanish), the game's declared language, English and Spanish
  ([Speech and languages](../architecture/speech-and-languages.md)).
- `auto_detect`: applies to a `SpriteWindow_Selectable` that is no command window and that no reader claims. Command
  windows are read whatever it holds ([Readers](../architecture/readers.md#command-windows)).
- `read_help`: the description is said only while the verbosity scheme says descriptions, as the full level does.
- `dialogue_pages`: each page cuts the previous one; off, each message is read whole and queued.
- `history_size`: the oldest lines go first; the history lasts the session.

## Verbosity

| Key | Default | Values | Effect |
|---|---|---|---|
| `verbosity` | `full` | `brief`, `medium`, `full`, or a scheme's name | The scheme in use for menus |

A player's schemes are kept in `verbosity.txt` in the data folder. A name that is not a scheme is said, and stepped
from, as `full`. The verbosity key, unbound by default, steps through the same values
([Readers](../architecture/readers.md)).

A scheme gives each [reading](glossary.md) a level, edited under Personalization; those levels are kept with the
scheme, not in `settings.ini`. Core declares its readings in `core/speech/verbosity.rb`
([Readings](reading-apis.md#readings)), and plugins and profiles add theirs. Two of them:

- `:camera_step`, in the map group: what a step of the [free camera](../architecture/guide-and-sound.md#free-camera)
  says. Brief says what stands on the tile, what the player's move there does (a jump, a slide, a teleport) and that a
  crossed tile cannot be stood on; medium adds the ground where it changes; full adds that the player cannot get there
  on foot.
- `:if_bubble_place`, declared by `plugins/speech_bubbles.rb` and, for both Infinite Fusion profiles, by
  `games/infinitefusion_common/speech_bubbles.rb`: where the character a speech bubble points at speaks from, said
  before its line from medium on. The player's own label for that character is said at every level.

## Navigation and pathfinder options

| Key | Default | Values | Effect |
|---|---|---|---|
| `auto_guide` | `false` | Flag | Starts the [cane](glossary.md) toward a target when it is selected |
| `auto_steps` | `false` | Flag | Starts the [step guide](glossary.md) toward a target when it is selected |
| `hide_unreachable` | `off` | `off`, `unreachable`, `room`, `other_rooms` | Which targets the list leaves out |
| `hide_noninteractive` | `false` | Flag | Leaves decorative events with no interaction out of the list |
| `scene_triggers` | `false` | Flag | Locates the invisible tiles that start a scene, in a category and with a ping of their own |
| `everything_extras` | `false` | Flag | Adds the targets of puzzles, surfaces and markers to the `:all` category |
| `target_order` | `walk` | `near`, `walk`, `fixed` | The order the locator keys go through the targets |
| `target_numbering` | `dynamic` | `off`, `dynamic`, `static` | The number said with each target |
| `name_items` | `true` | Flag | Names the item in a ball on the ground |
| `name_trainers` | `true` | Flag | Names a trainer with no name by its class, and whether it was beaten |
| `name_species` | `true` | Flag | Names a Pokémon drawn on the map by its species |
| `name_signs` | `true` | Flag | Names an invisible event with text by what the text says |
| `surface_cues` | `true` | Flag | Says the terrain under the player when it changes |
| `puzzle_assist` | `false` | Flag | Gives the hints and routes that solve puzzles |

- `hide_unreachable`: `unreachable` leaves out the targets the player cannot get to, and keeps them all when none can
  be got to. `room` also leaves out, on a map of several [rooms](glossary.md), the targets outside the player's room.
  `other_rooms` leaves out those alone, and keeps the targets of the player's room that have no route. Rooms are told
  apart by the transfers within the map that join them and, indoors, by how the map draws them, as the houses of a town
  that share one. A target whose room is not known yet counts as the player's. Of rooms joined by transfers, a filter
  that would leave nothing keeps the list whole. With any value but `off`, on such a map, the player's room comes first
  and the rest follow by rooms away, except in the fixed order. Ctrl with the coordinates key (Ctrl+M) steps through the
  four values.
- `scene_triggers`: a scene trigger is an event with no sprite nor tile, run by touch, whose page, entered from any
  side, says something and changes something that stays, with no transfer (`core/nav/scene_triggers.rb`). The page is
  read as the routes read it, never run; one that shows a message before the one asking its first question is read by
  its first answer, and a page that is only a question is a prompt, no scene. They go to the
  `:scenes` category, which shows only on a map that has one, and ping with the Scenes family. Neighbouring triggers that
  run the same page are one target, sounding from the middle one. Off by default, since knowing where a scene waits
  gives part of it away.
- `everything_extras`: each target once; a puzzle spot on an event stands for that event.
- `target_order`: by straight distance, by walking distance with the targets without a route last, or an order fixed
  while the player stays on the map.
- `target_numbering`: `off` says the place in the list; `dynamic` keeps each target's number while the player stays
  on the map; `static` also counts the targets the hide settings leave out, so numbers can skip.
- `name_items`: on a map where something drawn as an item is a wild Pokemon, all of that look are said as an object, since
  the names would give the false one away. An item nobody sees drawn, in a bin or a drawer of the map's own, is said as an
  object too (`Locator.item_told?`). With `puzzle_assist` on, each says what it is.
- `puzzle_assist`: on, the mod says what each control would change and how far a piece is from its goal, and routes
  may push several boulders or go first to the control that opens the way. In the Tile Puzzle minigame it also says
  where each piece goes and the next move toward the solution
  ([World and routes](../architecture/world-and-routes.md#the-tile-puzzles-next-move)), and the map's hidden items
  and the areas only the Lens of Truth shows are listed. Off, it says positions and states only.

## Advanced navigation

| Key | Default | Values | Effect |
|---|---|---|---|
| `route_style` | `shortest` | `shortest`, `balanced`, `straightest` | Which route is chosen among several |
| `avoid_grass` | `false` | Flag | Routes go round grass where wild Pokémon appear while the way round is not much longer |
| `avoid_trainers` | `false` | Flag | Routes go round the tiles seen by the trainers still to battle while another way exists |
| `route_reach` | `128` | `:reach` | The farthest target, in Manhattan tiles, that a route is searched for; with `path_algorithm` at `regions`, a map explored whole gives the way however far, and until then the target is told as the map still being worked out |
| `route_limit` | `effort` | `effort`, `time`, `none` | When a search gives up |
| `astar_max` | `2500` | `:astar` | Tiles a search may examine; four times that for the one that moves boulders |
| `route_budget_ms` | `12` | `:ms` | Milliseconds a route operation may take |
| `path_algorithm` | `regions` | See below | The search algorithm |
| `astar_weight` | `w150` | `w125`, `w150`, `w200`, `w300` | The heuristic's weight in weighted A* |
| `hpa_cluster` | `10` | `:hpacl` | The side of an HPA* cluster, in tiles |
| `edge_relax` | `false` | Flag | Lets a route reach exits and floors on the map's border that read as walls |
| `regions_background` | `true` | Flag | Explores the map a little on every map frame, so routes answer at once |
| `regions_slice_ms` | `8` | `:slice` | Milliseconds each map frame may explore once the player has stood still for a moment; 2 at most till then; shown with `regions_background` on |
| `neighbour_cache` | `true` | Flag | Keeps a copy of each neighbouring map for the steps off the map, instead of the engine building one per question |
| `neighbours_background` | `false` | Flag | Builds those copies ahead, one at a time, while the player stands still; shown with `neighbour_cache` on |

- `route_style`: `shortest` takes the fewest presses, then the fewest turns; `balanced` counts a turn as a press;
  `straightest` takes the fewest turns while the route stays within 5/4 of the shortest plus 4 presses, and the
  balanced route otherwise ([World and routes](../architecture/world-and-routes.md)).
- `avoid_grass`: each tile of grass costs `Routes::Moves::GRASS_COST` presses more, on a map whose own encounters put
  wild Pokémon on land. Grass here is what the game's own encounter test counts (`World::Terrain.wild?`): its grass
  tags and any other it adds, as Desolation's sand. With no other way, the route crosses the grass.
- `avoid_trainers`: the trainers of the map not yet battled count as watchers, and walks keep off what they see
  ([World and routes](../architecture/world-and-routes.md#watchers)). With no other way, the route crosses their
  sight, and a walk's line ends saying so.
- `route_limit`: `effort` stops a search once it has examined `astar_max` tiles, `time` stops the whole route
  operation after `route_budget_ms`, and `none` never stops. `astar_max` shows with `effort` and `route_budget_ms`
  with `time`.
- `path_algorithm`: `regions`, `astar`, `weighted`, `greedy`, `dijkstra`, `bfs`, `dfs`, `jps` or `hpa`. The row's
  help is the chosen algorithm's own (`help_algo_<value>`). `hpa_cluster` shows with `hpa`.
- `astar_weight`: 1.25, 1.5, 2 or 3; shows with `path_algorithm` `weighted`. A higher weight examines fewer tiles,
  and the route may stray further from the shortest.

## Audio options

| Key | Default | Values | Effect |
|---|---|---|---|
| `sound_nav` | `full` | `off`, `basic`, `full` | Which navigation sounds play |
| `sonar_only_locatable` | `false` | Flag | The sonar plays only for what the locator keys reach |
| `game_bump` | `false` | Flag | Also plays the game's own bump at a wall |
| `audio3d_output` | `binaural` | `binaural`, `stereo`, `mono`, `quad`, `surround51`, `surround71` | How the positional engine reaches the speakers |
| `audio3d_pitch_north` | `120` | `:pitch` | The pitch of a sound straight north of the listener |
| `audio3d_pitch_south` | `80` | `:pitch` | The pitch of a sound straight south |
| `audio3d_pitch_west` | `100` | `:pitch` | The pitch of a sound straight west |
| `audio3d_pitch_east` | `100` | `:pitch` | The pitch of a sound straight east |
| `audio3d_volume` | `80` | `:vol` | Master volume of the positional engine |

- `sound_nav`: `off` plays no footsteps or walls and does not start the positional engine; `basic` plays footsteps
  and wall cues; `full` adds the sonar, water, wind and the radar. The guide, puzzles and minigames sound in every
  mode ([Guide and sound](../architecture/guide-and-sound.md)).
- `game_bump`: off, the game's bump is silent while the mod's wall cue is on.
- `audio3d_output`: `binaural` goes through the HRTF. The others pan each sound between their speakers. `quad`,
  `surround51` and `surround71` need those speakers set up in Windows: a device with fewer channels plays the largest
  layout that fits, and the player is told. Occlusion, air absorption, distance and the families' tones apply in every
  output.
- `audio3d_pitch_north`, `audio3d_pitch_south`, `audio3d_pitch_west` and `audio3d_pitch_east`: `mono` and `stereo` have
  no speakers in front or behind, so a sound tells its direction by its pitch, in percent of its own. North is up on
  the map, since the listener always faces north. A sound between two directions takes each one's share by how far
  toward it it lies, and a sound on the listener keeps its pitch. The defaults are the engine's own tilt. The four
  rows show while `audio3d_output` is `stereo` or `mono` and the positional engine is up
  ([Positional audio](../architecture/guide-and-sound.md#positional-audio)).
- `sonar_only_locatable` shows with Sonar, `game_bump` with Navigation on, and `audio3d_output` and `audio3d_volume`
  with Navigation and engine.

## Sound families

The screens Sounds on, Volumes, Frequencies and Pitch hold one row per family and kind, built from the families in
`core/sound/catalog.rb` (`Sound::Catalog.rows`).

- Switch (`:flag`, Sounds on): off, the family's sounds play nothing. Every switch defaults to `true`.
- Volume (`:vol`, Volumes): the family's volume; 0 plays nothing.
- Frequency (`:vol`, Frequencies): how often a ping repeats, from 1.5 seconds between pings at 0 to 0.15 seconds at
  100 (`PokeAccess.freq_to_seconds`).
- Pitch (`:tone`, Pitch): 50 plays the recording, and each step of 5 is a tenth of an octave, to an octave down at 0
  and up at 100 (`PokeAccess.tone_to_pitch`). A sound played without the positional engine keeps its pitch inside the
  range its catalog entry allows. Every pitch defaults to `50`.

A row shows under the family's condition. A family without its own row of a kind uses another family's, named in the
tables.

| Family | Switch | Volume, default | Shows | Marks |
|---|---|---|---|---|
| People | `sound_people` | `audio3d_npc`, 85 | Sonar | A person nearby |
| Objects | `sound_objects` | `audio3d_object`, 85 | Sonar | An object to examine |
| Hazards | `sound_hazards` | `audio3d_hazard`, 85 | Sonar | A puzzle hazard, such as spikes or a beam |
| Traps | `sound_traps` | `audio3d_trap`, 85 | Sonar | A puzzle obstacle that moves |
| Controls | `sound_controls` | `audio3d_control`, 85 | Sonar | A lever, button or switch |
| Pushes | `sound_pushes` | `audio3d_push`, 85 | Sonar | A block or boulder to push |
| Belts | `sound_belts` | `audio3d_belt`, 85 | Sonar | A tile that carries the player |
| Doors | `sound_doors` | `audio3d_door`, 85 | Sonar | A door or map exit |
| Exits | `sound_exits` | `audio3d_exit`, 85 | Sonar | A crossing at the map's edge |
| Teleporters | `sound_teleporters` | `audio3d_teleporter`, 90 | Sonar | A teleporter, portal or elevator |
| Marks | `sound_marks` | `audio3d_mark`, 85 | Sonar | A marker the player set |
| Scenes | `sound_scenes` | `audio3d_scene`, 85 | Sonar | A scene trigger, with `scene_triggers` on |
| Water | `sound_water` | `audio3d_water`, 70 | Sonar | The water nearby, as a loop |
| Shore | None | `audio3d_shore`, 40 | Sonar | While surfing, the nearest land to get off onto |
| Wind | `sound_wind` | `audio3d_wind`, 55 | Sonar | A wall on each side, as a loop |
| Steps | `sound_steps` | `footstep_volume`, 80 | Navigation on | The player's footsteps |
| Wall | `sound_wall` | `wall_volume`, 80 | Navigation on | A bump into a wall |
| Interact | `sound_interact` | `interact_volume`, 80 | Navigation on | A bump into something to use: a sign, a person or an object |
| Guide | None | `event_volume`, 70 | Always | The guide toward the target |
| Jumps | `sound_jumps` | `jump_volume`, 70 | Always | A ledge the route jumps |
| Ledges | `sound_ledges` | Jumps' | Navigation on | A ledge in front of the player |
| Radar | `proximity_radar` | `radar_volume`, 31 | Navigation full | Something to interact with in front |
| Grid | `sound_grid` | `puzzle_volume`, 70 | Always | The cell of a puzzle grid |
| Minigame | `sound_minigame` | `minigame_volume`, 60 | Always | The rhythm or closeness in a minigame |

| Family | Frequency, default | Pitch |
|---|---|---|
| People | `audio3d_freq_npc`, 90 | `audio3d_tone_npc` |
| Objects | `audio3d_freq_object`, 10 | `audio3d_tone_object` |
| Hazards | `audio3d_freq_hazard`, 10 | `audio3d_tone_hazard` |
| Traps | `audio3d_freq_trap`, 10 | `audio3d_tone_trap` |
| Controls | `audio3d_freq_control`, 10 | `audio3d_tone_control` |
| Pushes | `audio3d_freq_push`, 10 | `audio3d_tone_push` |
| Belts | `audio3d_freq_belt`, 10 | `audio3d_tone_belt` |
| Doors | `audio3d_freq_door`, 70 | `audio3d_tone_door` |
| Exits | `audio3d_freq_exit`, 70 | `audio3d_tone_exit` |
| Teleporters | `audio3d_freq_teleporter`, 70 | `audio3d_tone_teleporter` |
| Marks | `audio3d_freq_mark`, 80 | `audio3d_tone_mark` |
| Scenes | `audio3d_freq_scene`, 10 | `audio3d_tone_scene` |
| Water | None | `audio3d_tone_water` |
| Shore | None | Steps' (`footstep_tone`) |
| Wind | None | `audio3d_tone_wind` |
| Steps | None | `footstep_tone` |
| Wall | None | `wall_tone` |
| Interact | None | `interact_tone` |
| Guide | `guide_freq`, 75 | `guide_tone` |
| Jumps | None | `jump_tone` |
| Ledges | None | Jumps' (`jump_tone`) |
| Radar | None | `radar_tone` |
| Grid | None | `grid_tone` |
| Minigame | None | None |

The Frequencies screen also holds `guide_rhythm` after `guide_freq`:

| Key | Default | Values | Effect |
|---|---|---|---|
| `guide_rhythm` | `distance` | `distance`, `constant` | How the guide's period changes with the target's distance |

With `distance`, the period `guide_freq` sets grows with the target's distance, up to twice as long at
`Guide::FALLOFF` tiles or more; with `constant`, it stays as set. The Sounds on screen also lists the Guide sound row
(`lbl_on_guide`) before `sound_jumps`. That row switches the cane as its key does and is not a setting: the
file does not save it.

## Walls and occlusion

| Key | Default | Values | Effect |
|---|---|---|---|
| `audio3d_occlusion` | `hide` | `hear`, `occlude`, `hide` | What becomes of a person, object or door behind a wall |
| `audio3d_air` | `false` | Flag | Distant sounds lose treble |
| `audio3d_wall_range` | `3` | `:tiles` | How far a wall is felt for the wind |
| `audio3d_wall_falloff` | `50` | `:vol` | How fast the wind drops with the wall's distance |
| `audio3d_desk_range` | `2` | `:desk` | How far a counter's attendant is heard through a wall |

- The first four show with Sonar; `audio3d_desk_range` shows while `audio3d_occlusion` is `hide` and shown.
- `audio3d_occlusion`: `hear` plays the sound as usual, `occlude` muffles it and `hide` silences it.
- `audio3d_wall_falloff`: a higher value leaves only the nearest walls audible.
- `audio3d_desk_range`: the attendants of a service counter, such as a nurse or a clerk, stay audible within that
  many tiles while `hide` silences the rest; 0 silences them too.

## Advanced positional audio

| Key | Default | Values | Effect |
|---|---|---|---|
| `audio3d_range` | `12` | `:sonar` | The sonar's range for people and objects |
| `audio3d_alt_dist` | `5` | `:tiles` | Two cues this close play in turns rather than at once |
| `guide_distance` | `3` | `:gdist` | How many tiles to the side the guide and the jump play |

`audio3d_range` and `audio3d_alt_dist` show with Sonar. `guide_distance` shows with Navigation and engine and applies
when the next step goes left or right. Up and down, the guide plays from the centre, higher ahead and lower behind.

## Debugging

The Debugging screen leads to two more. Diagnostics (`debug_diag`) holds the dump rows, the session recorder and the
self-check, described in [Diagnostics](../architecture/diagnostics.md). Navigation (`debug_nav`) holds these settings:

| Key | Default | Values | Effect |
|---|---|---|---|
| `transfer_active_page_only` | `true` | Flag | An exit is a tile whose event's active page transfers the player |
| `route_stats` | `false` | Flag | Adds the algorithm, the tiles examined and the time to each route said |
| `revert_surf_sound` | `false` | Flag | Leaves out the shore cue while the player surfs |
| `neighbour_cache_size` | `16` | `:nmaps` | How many neighbouring maps `neighbour_cache` keeps; shown with it on |
| `near_events` | `true` | Flag | Shows the game only the events around a step when asking about it ([Passability probe](../architecture/world-and-routes.md#passability-probe)); changing it asks everything again |

`transfer_active_page_only` off counts every page of the event, so a character whose cutscene changes maps reads as
an exit.
