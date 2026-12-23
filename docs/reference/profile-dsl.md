# Profile DSL

This page lists what a [profile](glossary.md) declares: the keys of `games/<profile>/manifest.rb` and every method
its `PokeAccess::Game.define` blocks can call, with arguments and effect. [Loading](../architecture/loading.md)
explains how profiles load, and [Add a profile](../guides/add-a-game-profile.md) gives the steps to write one.

## Manifest keys

`games/<profile>/manifest.rb` evaluates to a Hash. `loader/boot.rb` also accepts a bare Array, read as `:modules`.

| Key | Value | Effect |
|---|---|---|
| `:modules` | `%w[...]` of file names without `.rb` | The profile's files, evaluated in this order |
| `:plugins` | `%w[...]` of reader names, or `:auto` | The [plugin readers](glossary.md) the profile loads |
| `:imports` | `%w[...]` of `<name>_common` folders | The [shared profiles](glossary.md) the profile loads |

- The loader evaluates core, then the plugin readers that the profile and its shared profiles declare, then each
  shared profile's modules in `:imports` order, then the profile's own.
- `:auto` loads each reader whose [probe](glossary.md) the running game has. Only `games/generic/manifest.rb` uses it.
- A module, plugin reader or shared profile the manifest names and the disk lacks is logged to the game's
  `accessibility/data/loader_error.txt` and skipped.
- The launcher finds the shared profiles to install by reading `:imports` as a `%w[...]` literal of names that end
  in `_common`. Written any other way, the profile loads without them.
- `test/static/manifest_check.rb` requires every `.rb` file of the folder in `:modules` exactly once, each entry
  with its file. The `compat` script a catalog entry names is the exception.

```ruby
# games/reborn/manifest.rb (shortened)
{
  :imports => %w[rv_common],
  :modules => %w[
    constants
    own_voice
    fight_menu
  ],
  :plugins => %w[fl_roulette]
}
```

## Game.define

`PokeAccess::Game.define(name = nil) { ... }` runs its block on a `PokeAccess::Game::Definition`, whose methods are
listed below. Each method forwards to one registration call of the toolkit, named in the tables. A profile may call
`Game.define` in any number of files; every block adds registrations.

- The first name given that does not end in `_common` is the profile's name, `Game.profile_name`. With none, the name
  is the `profile` of the game's `installed.json`, and `generic` becomes `generic:<game title>`.
- The name stamps the player's tag, mark and map-name files as `# game: <name>`. An import stamped with another
  game's name is refused (`core/foundation/dictionary.rb`).
- An `override` carries the name in `Hooks.overrides`, as `game_<name>`. A `kernel` wrapper that cannot be installed
  is written to the marker file under `game_<name>_<function>`.
- `test/static/profile_names_test.rb` requires the first define in a profile's load order to name the profile's
  folder, and every define in a shared profile to name the shared profile.
- A core helper calls `Game.define` with the name it receives: `PokeAccess::SpriteButtonMenu.define(game, bare = [])`
  binds the reader of a sprite-button pause menu.

```ruby
# games/opalo/constants.rb
PokeAccess::Game.define("opalo") do
  key_hints "Z" => :a, "X" => :b, "C" => :c, "D" => :z
  surf_company(:dependents) { $game_switches[Following_Activated_Switch] }
end
```

## Settings and names

| Method | Arguments | Effect |
|---|---|---|
| `config(key, value)` | a `Config` key and its value | Assigns `Config.<key>` |
| `setting(key, default, kind, group, label, help, opts = {})` | as `Config.define` | Adds a menu setting of the game's own |
| `settings_menu(id, label, parent = :top)` | group id, i18n key, parent group | Adds a menu for the game's own settings |
| `button_labels(map)` | button => i18n key | Names the game's buttons on the remap screen |
| `key_hints(map)` | painted letter => action | Says each letter of the game's hints as the action's key now |
| `names(table, map)` | table name; id => i18n key or literal | Adds the game's own names to a core name table |
| `trainer_part(key)` | part name; block | Defines or replaces a part of the trainer line |
| `trainer_order(keys)` | part names | Sets the parts of the trainer line and their order |
| `remap_extra(sym, key, label, opts = {})` | action, the raw key the game reads, i18n key; `:button`, `:control` | A raw-key action on the remap screen |
| `key_defaults(map)` | action => key | Ships actions on other keys in this game |
| `field_key_defaults(map)` | action => key | The same, out of battle alone |

- `config` assigns the value directly, without the `:config_changed` event. For a menu setting it is the game's
  default: the boot applies `settings.ini` afterwards, and a value stored there replaces it. Two keys outside the
  menu are set by profiles: `money_label`, the i18n key of the money amount (`:tr_money` by default), and
  `gender_numbers`, option number => label key for a gender choice drawn in pictures. The menu settings are in
  [Settings](settings.md).
- `setting` declares a setting that only this game has, listed in the menu wherever the profile (or the common
  declaring it) loads, and stored in `settings.ini` like the rest; its label and help keys go in `lang/`. Its kind is
  one of the mod's or a list of values, each said by the key `<key>_<value>`. Its group is any of the mod's menus
  ([Settings](settings.md#menu-screens)) or one the profile declares with `settings_menu`, which hangs from the top
  screen or from another group and is listed only while one of its settings shows. The Infinite Fusion common
  declares `:infinitefusion` this way, with `if_dex_startup` (`:always`, `:new`, `:saved`) for the custom Pokedex
  download.
- `key_hints` fills `Config.key_hint_letters`. An action is a button such as `:a` or `:z`, or an action a profile
  registers with `remap_extra`. `PokeAccess::KeyHints::RGSS_LETTERS` holds RPG Maker XP's default letters. Only
  letters checked against the code that reads the key belong in the map; only the key token of a hint changes.
- `names` takes `:status_names`, `:weather_names`, `:field_weather_names` or `:command_names`. A literal string serves
  a game in Spanish only. `:command_names` holds the words of the battle commands a game cuts from a picture: by the
  text its menu gives the command in gen 6 (`"Mochila" => :rem_menu_bag`), by the key of core's word in later ones
  (`:bt_cmd_bag => :rem_menu_bag`).
- `trainer_part` takes a block given the player object, answering a fragment or nil. A new name joins the end of the
  order. Core's parts are `:name`, `:money`, `:badges`, `:pokedex` and `:playtime`; the info key on the map and the
  trainer card say them joined, each part that answers.
- `trainer_order` leaves out of the line every part it does not list.
- `remap_extra` registering a symbol again replaces its row. The remap screen lists the extras after the game's
  buttons. `key` is the virtual-key the game reads, or mkxp-z's name for its letter (`:M`) when the game reads it by
  name. With `:button`, the game also reads it as that constant of its own `Input`, and the entry moves both reads.
  `:control` names the action as the game's own key-binding screen lists it (FL's Set the Controls), whose row for that
  action then says the key the mod moved it to; any other row holding the same key says its own.
- `key_defaults` takes any action of the remap screen: a game button, an extra or a mod key. A key is `"N"`, `"F6"`,
  `"Alt+M"`, `"Alt"`, or `"None"` for no key at all. It reads as if the player had bound it: the remap screen says it and
  restores it, and nothing is saved.
  `test/static/key_defaults_test.rb` refuses two actions on one key and a key no entry can take ([Keys](keys.md)).

## Hooks

| Method | Forwards to | Block gets |
|---|---|---|
| `after(cname, meth, opts = {})` | `Hooks.after_hook` | instance, result, args |
| `before(cname, meth, opts = {})` | `Hooks.before_hook` | instance, args |
| `around(cname, meth, opts = {})` | `Hooks.around_hook` | instance, the next call, args |
| `on_paint(cname, meth, opts = {})` | `Hooks.on_paint` | instance, the rows the method painted, args |
| `clear_info_on(cname, meth = :pbEndScene)` | `Hooks.clear_info_on` | none |
| `read_on_open(cname, meth = :pbStartScene, opts = {})` | `Hooks.read_on_open` | the scene; answers the text |
| `override(target, meth)` | `Hooks.override`, tagged `game_<name>` | receiver, original, args |
| `kernel(fname, timing = :before)` | `Hooks.wrap_kernel` | args and result; args and the next call for `:around` |

The options, timings and failure behavior of each registrar are in the [hooks API reference](hooks-api.md).

- `around` bodies call the next call to run the game's method.
- `on_paint` is for reading what a method paints: it runs the method, hands the block the rows and gives the game the
  method's value.
- `clear_info_on` forgets the line a screen published for the info key when that method closes it.
- `read_on_open` says the text queued; nil or an empty text says nothing.
- `override` through the DSL takes no options, so a target that does not resolve goes to `Hooks.missing`.
- An option no verb reads, or a word out of its list, does nothing: `PokeAccess::Declared.unknown` keeps it with its line,
  the diagnostic dump shows it (`declared:`) and `profile_load_test.rb` fails on it.
- `kernel` takes `:before`, `:after` or `:around`. A function found nowhere goes to `Hooks.fn_absent`.

## Readers

| Method | Forwards to | Block gets |
|---|---|---|
| `screen_reader(cname)` | `Menus.def_extractor` | window, index; answers the focused option |
| `focus_reader(cname, opts = {})` | `FocusReader.define` | entry, index, scene with `:items`, else index, scene |
| `info_window(cname, key, slot, opts = {})` | `InfoWindow.watch` | no block |
| `hall_of_fame(*cnames)` | `HallOfFame.bind` | no block |
| `poll_each_frame` | `Frame.each_pulse` | nothing |
| `message_speaker` | `PokeAccess.message_speakers` | the message about to be shown; answers the name its box shows, or nil |
| `painted_move_power(name)` | `SummaryGameData.painted_power` | no block |
| `diag_section(name, group = :scene)` | `Keys.register_diag_section` | the array of output lines |

- `screen_reader` reads the focused option of a command window class. Among the registered classes the window
  belongs to, the most derived wins, the first registered on a tie. A block that raises is logged once to the
  marker file, and the generic read takes over.
- `focus_reader` says the focused entry of a screen whose cursor is an index, each time the index moves. The first
  read is queued and later ones interrupt; a nil line says nothing. With `:close`, the method that closes the screen,
  each line also stays on the info key until then. Its options are those of `FocusReader.define`
  ([Command windows and focus readers](reading-apis.md#command-windows-and-focus-readers)).
- `info_window` watches an [information window](glossary.md), a `@sprites` entry repainted with `text=`, and reads it
  when its text changes while the scene runs. `slot` is the window's dedup symbol, distinct per window of one scene.
  A class the game lacks registers nothing; the diagnostic dump lists a window never found. Its options are those of
  `InfoWindow.watch`, in the same section of the reading APIs.
- `hall_of_fame` binds the member panel, banner and trainer box readers (`writePokemonData`, `writeWelcome`,
  `writeTrainerData`) to each class given, for a game's own copies of the Hall of Fame; core binds the stock classes.
- `poll_each_frame` runs its block on every pulse, after every `Input.update`, in every scene, after the remap and
  the global keys. It serves a menu the game drives from a blocking loop of its own. A block that raises is logged
  once.
- `message_speaker` serves a game that draws the speaker's name in a window of its own beside the message box (a
  name box a script loads before the message): each message the dialogue reader says is led by the name the block
  answers ("Erika: ..."), asked just before the message is said. Blocks are asked in registration order, the first
  name wins, and with none answering a head another reader promised stays. A block that raises answers no name.
- `painted_move_power` names the figure the game's summary pages paint a move's power by: `:display_damage`, the
  default (v20 to v21.1, La Base de Sky, Royal), or `:display_power` (Añil).
- `diag_section` adds a section to the full diagnostic dump and to one group of the Diagnostics screen: `:audio`,
  `:events`, `:perf`, `:map` or `:scene` ([Diagnostics](../architecture/diagnostics.md)).

## Pictures

| Method | Arguments | Effect |
|---|---|---|
| `picture_texts(map)` | picture file name => text | Says the text when the picture is shown |
| `picture_texts_multibuild(base, map)` | language; name => language => text | The build's text, else `base`'s |
| `on_picture` | block given the name and the show arguments | Runs on every picture shown |

A text is an i18n key or a literal. A picture shown again before it is erased is not said again. `picture_texts_multibuild`
serves a game released as one build per language: `base` is the pictures' own language, and the text is picked by
the build's language (`GameLang`), never the player's ([Speech and languages](../architecture/speech-and-languages.md)).

## Events in the locator

| Method | Arguments | Effect |
|---|---|---|
| `event_name` | block given the event; answers a name or nil | Names events before core does |
| `name_event(label, opts)` | i18n key, string or lambda; `:map` and `:event`, or `:sprite` alone; `:sprite`, `:editor`, `:when`, `:category` | Names events by place or sheet, with no block |
| `stock_crowd(opts)` | `:set`, which set of sheets: Essentials' own unless told, `:redrawn` or `:hgss`; `:except`, the numbers of the sheets the game drew anew | The game carries a set of townsfolk's sheets many games have, whose wearers are said by what the sheet draws: `NPC 01` to `NPC 28`; with `:redrawn`, the fourth-generation set under the same names, up to `NPC 88`; with `:hgss`, `HGSS_000` on |
| `sheet_names(map)` | sheet file name => words or `lang/` key | The words an event wearing the sheet is said by when nothing better names it; a key is said in the player's language |
| `own_named_sheets(re)` | regexp on the sheet's file name | Sheets whose events go by their own names: no species is read from the file's |
| `trainer_names(re)` | regexp on the event's own name | A name that only marks the event for its sight |
| `battle_call(re, kind)` | regexp on a script call; `:trainer` or `:wild` | A call of the game's own that starts a battle of that kind |
| `event_category(cat)` | category; block given the event | Files the events the block accepts under `cat` |
| `event_hidden` | block given the event | Leaves the events it accepts out of the locator and the sonar |
| `name_mark` | block given the target; answers words or nil | Words said after the name in the target line |
| `hazard(pattern, label)` | regexp on the sprite name, i18n key | Names the event, files it as an object, cues it |
| `teleporter(pattern)` | regexp on the sprite name | A transfer event wearing it is an exit, with the teleporter cue |
| `transfer_script(pattern)` | regexp; optional block given the match, answers a map id or `[map, x, y]` | A script call that transfers the player |
| `script_edges` | block given the map id; answers nil or the ways (2, 4, 6, 8) open now | Borders the game crosses by script, listed as exits |

- `event_name` rules run newest first, after the player's own label. `event_category` rules run newest first, and
  the player's own category still wins. `name_event` entries answer before both: by the event's own map and id
  (`:event` takes an id, a list or a range), else by the sheet it wears anywhere. `:sprite` and `:editor` guard a
  place, so an update that moves the event leaves it alone; `:when` and a lambda label get the event if they take an
  argument. The first entry whose guards hold names the event, and one that names nothing leaves it to the rules; the
  category comes from the first that gives one. An entry with neither `:map` and `:event` nor `:sprite` is refused. `name_mark` words come in registration order, none twice.
- `sheet_names` serves an event with no name of its own. For a person, the speaker its live page's first message names
  still comes first; for an object the words do, as whoever speaks beside it is someone else. Both come before the plain
  person or object. A key is the sheet's file name without its folder,
  case aside, a trailing number or a copy mark left out.
- `own_named_sheets` is for a sheet that draws another Pokémon than its file name tells, and for one the game calls by
  another species' name (Ashen Frost's Zapdos, Fearow). Without it, the species the sheet is named after replaces a name
  that is another species' or the start of its own.
- `trainer_names` takes names such as Insurgence's `Angry(3)`, which only give the event's sight, as the stock
  `Trainer` alone is taken: the locator says the event by what it does, a trainer by its battle.
- `battle_call` is read before the stock wild and trainer calls, both by the locator's roles and by the sight of the
  watchers that fight.
- `PokeAccess::Locator.teleport_cause(name) { |from, to| ... }`, called from a profile, says why a teleport within the
  map happened in place of the teleport line. The block gets the places left and reached, each `[x, y, map id]`, and
  answers the line, or nil for a teleport not its own. While the game still drives the player with a move route, only a
  teleport with a line of its own is said.
- An `event_category` rule decides between `:people` and `:objects`, for an event with a sprite that does not
  transfer the player. The locator files exits, signs and extras by what the event does (`Locator.in_category?`).
- `PokeAccess::World::Lens` answers for Drimer's Eye/Lens of Truth in any of its copies (Z, Vitro, Edas, Perseida), for a
  profile to read instead of its own: `on?` (in use), `range`, `kind(ev)` (`:hide`, `:show` or nil), `reaches?(ev)` (in
  use and within range of the player), `events` and `item_name`. `World::Lens.declare(opts)`, called from a profile, tells
  what the script does not: `:name`, the i18n key of a lens no item works (a power the story gives; without it, the
  core's `lens_name`); `:usable`, a lambda answering whether the player can use it now; `:comments => true` for a copy
  that also reads `hideEvent` and `showEvent` comments; `:ends_on_events => true` for one any running event puts down, or a lambda answering it as things stand.
  The routes and the locator's `:lens` category read it too ([World and routes](../architecture/world-and-routes.md)).
- `transfer_script` serves doors that transfer the player by a script call instead of the Transfer Player command. The
  block reads the destination from the game's own constants or tables, and never runs the game's script. Without a
  block, a first group of digits is the map id, and a second and a third the tile. A call that names no map, as a way
  out that returns where the player came from, is still a door: it is said as an exit, and a route ends on it.
- `script_edges` serves maps whose borders move the player with no connection and no event, as a step taken onto the
  border toward the outside (Reminiscencia's dungeon rooms). The block answers, for the map, the sides that lead on
  now. Each open side is one exit, on the tile just inside the border nearest its middle, named by its way ("exit to
  the left") and numbered clockwise from the top. The arrival line says which way to step out. The list is built anew
  on each question, since a game can redraw a room under the same map id.

## Field moves

| Method | Arguments | Effect |
|---|---|---|
| `field_move_item(move, item)` | move, item | The item lets the player use the move with no Pokémon that knows it |
| `field_move_tool(move, items, only = false)` | move, item or list, `only` | The items, all in the bag, stand in |
| `field_moves_unnamed` | none | Obstacles are said without what clears them |
| `surf_company(kind)` | `:anyone` or `:dependents`; optional block | The check the game's own Surf makes for company |
| `field_gate(pattern, label, item)` | regexp on a script, label key, item or key | An obstacle the game's own item clears |
| `clearing_means(key, name, assist = false)` | `field_gate`'s key, lambda, boolean; block | What clears it where no item does |
| `script_condition(pattern)` | regexp; block given the match, context | A script call the event conditions test |

- `field_move_tool` still asks for the move's badge. With `only`, the tools are the one way to use the move.
- `field_moves_unnamed` is the generic profile's one rule: nobody checked how an unknown game clears its obstacles.
- `surf_company` is for a Surf that differs from its version's, which refuses with someone along: while a dependent event
  follows the player up to Essentials 19, and by `can_ride_vehicle_with_follower?` from 20. `:anyone` declares one that
  asks nothing of who walks along; `:dependents`, the version's own, unless the block answers true.
- `clearing_means`: the block tells whether the player has it now (true, false, or nil where that cannot be read), and the
  lambda names it, for a party's move of a type or a move with a tool of its own. With `assist`, only the puzzle assist
  names it, as the game never does; without it the routes say the obstacle alone.
- `script_condition` blocks answer the value the call returns, or `:unknown`.

## Terrain and passability

- `terrain_rule(owner = nil)`: terrain that moves the player once they arrive on it. The block gets x, y and the
  direction and answers the `[x, y]` the player ends on, `[x, y, presses]` for ground ridden across with the key held,
  false when the step cannot be taken, or nil off its terrain.
- `held_key_ground(owner = nil)`: tiles where the direction key has to stay held. The block gets x and y and answers
  true on such a tile.
- `terrain_exit(owner = nil)`: terrain the player leaves by a move of its own. The block gets x, y and the direction
  and answers the `[x, y]` the press lands on, `[x, y, presses]` for a move walked rather than hopped (a side stair),
  false when it fails, or nil off its terrain.
- `assisted_step(owner = nil)`: an action that gets the player past what stops a walk, for the assisted route. The
  block gets x, y, the direction and the bridge level and answers a `Routes::Moves::Step` with its gate, or nil. For walls
  scaled by an event of their own that asks for an item, `Routes::ClimbWalls` keeps the map's walls and makes the step.
- `tile_cost(owner = nil)`: tiles a route goes round while the way round costs fewer presses. The block gets x and y
  and answers the presses of more that stepping on the tile counts as, 0 or nil for none. A hop or a slide pays each
  tile it crosses, and a carry or a warp the tile it lands on. With no other way the route still crosses them.
- `watchers(maps = nil, opts = {})`: events on `maps` (a map id, a list, or nil for every map) that see the tiles
  ahead of them, as a trainer does. Walks keep off the tiles they see while another way exists, and the free camera
  says who sees a tile. `:events` picks them: a list of ids, a `Regexp` of the name, or a block of the event. By
  default it picks those named for their sight as the era's engine reads the name (`Trainer(n)` alone before the
  GameData era, `trainer(n)` or `sight(n)` anywhere in it from then on), on a page started by event touch, so a
  battled trainer drops out. `:range` is how far they see: a number, or a block of the event. By default it is the
  number in the name, and 0 sees the watcher's own tiles alone. `:through => true` makes the sight pass walls and
  events, and `false` stops it where the watcher could not walk on. By default it passes them only for a watcher that
  walks through, as the engine does. A watcher counts while it is drawn. One that patrols is read along its page's
  whole move route ([World and routes](../architecture/world-and-routes.md#watchers)). An unknown key, or the options
  given without the maps, raises `ArgumentError`.

```ruby
# Realidea's snow field (sketch): fifteen lookouts named "Trainer(4)" that walk through, so their sight passes the trees
watchers(129)
# A guarded hall (sketch): two guards picked by id, their sight stopped by the walls
watchers(42, :events => [3, 4], :through => false)
```

- `sight_names(re)`: how the game's engine reads a watcher's sight from its name, with the range in `$1`, where it is
  not its era's. `PokeAccess::Routes::Sight::ANYWHERE_NAME_RE` takes `Trainer(n)` anywhere in the name (Awakening,
  Solar Light, Soulstones 1, Uranium); Insurgence adds its moods, `Angry(n)` and the like.

- `plain_passability`: the game's player passability reads nothing an event's end can change besides the map's tiles,
  tileset and events and the mode, checked against its scripts. The answers of the
  [passability probe](glossary.md) then outlive an event's end.
- `raw_branch_switches`: the game's Conditional Branch reads a switch named `s:<script>` as stored, its script left
  unrun, though its pages' conditions run it, as Essentials 16 does (Insurgence, Uranium).
- `early_minigames`: the game's Mining and Slot Machine are the copies before Essentials 16, where a hammer blow takes 3
  of the wall's 49 hits and sevens of both colors pay in two orders alone (Insurgence, Uranium, Zeta and Omicron).
- `loose_pushes`: the game pushes its pushables after the plain `passable?` check, not the strict one.
- `pull_script(pattern, tap = false)`: a script the game moves its pushables with that also lets the player pull them,
  the action button facing one. With `tap`, a short press of a direction turns the player in place, so a pushable that a
  longer press would push can be faced and pulled too; the route then asks for the short press.
- `push_script(pattern, move = nil)`: a script the game moves its pushables with, tried before the stock ones, and the
  field move it needs. A block, when given, is the condition the game moves them under, asked as a route is searched
  with the tile the move would leave the pushable on.
- `act_sides`: the facings the action button works an event from, where its page cannot tell. The block gets a live
  event and answers a list of facings (2, 4, 6, 8), or nil to leave it to the page.

The `owner` of a terrain rule is a Hash of the tiles the rule answers for. Without one, the rule is asked on every
tile.

| Owner key | Takes in a tile by |
|---|---|
| `:tags` | its terrain tag number |
| `:kinds` | its terrain kind |
| `:flags` | a terrain flag |
| `:tiles` | a block given x and y, reading only the map's tiles and events |
| `:maps` | the map's id among those listed, beside the other keys (never prefixed) |

A list may come as a block, read when asked. `assisted_step` takes the keys prefixed `front_`, for the tile in front.
An unknown key raises `ArgumentError`. `:assist => true`, never prefixed, makes the rule count with the puzzle assist
alone, on the tiles the other keys name or, with none, on any: without the assist the routes take those tiles as if
the rule were not there, so a route round the tiles that punish does not give the answer away. `:maps`, never
prefixed either, makes it count on those maps alone: a list of map ids, one id, or a block giving them. On any other
map the core asks none of its tiles, so its `:tiles` block is not called there, tile by tile, by the routes, the map's
scan or the free camera; with no other key it takes in every tile of its maps. A rule counts on a map only when its
owner takes in some tile of it, so a rule for another map's tiles keeps JPS and HPA* there. A registered
`assisted_step` makes every target no walk reaches set off the assisted search and the assisted regions
(`Pathfinder.assist_possible?`), on every map, or with `:maps` on those alone. State the game's passability reads
beyond the map goes in with
`PokeAccess::World::Probe.mode_reader`, which profiles call directly
([World and routes](../architecture/world-and-routes.md)).

## Free camera

The [free camera](../architecture/guide-and-sound.md#free-camera) (Alt+K) moves over the map one tile at a time, says
what each tile holds and stops where the player would stop. A profile adds to what it says of a tile with
`camera_tile(owner = nil)`, whose `owner` is read as a terrain rule's (above) and which forwards to
`Camera.tile_reader`.

- The block gets x and y and answers a line, a list of lines, or nil.
- The lines are said with what stands on the tile, as the camera steps onto it and with the info key while the camera
  is there. A line that repeats another part is said once.
- An error in the block is logged once, and the tile is said without its lines.
- Spoken text comes from the language files, as everywhere else.

The core reads the names of the map's declared puzzle points with it: each `spot`, cell, statue, control and named event
of a `mechanic` is said on its tile (`Puzzles.names_at`).

A reader for one map's tiles names it with `:maps`, so the camera does not call it on the others. A line that stays
the same over a stretch of tiles (a current, a watcher's sight) lets Shift go through it: a long move stops where what
a tile says changes.

```ruby
PokeAccess::Game.define("example") do
  camera_tile(:tags => [16]) { |x, y| PokeAccess::I18n.t(:example_current) }
  camera_tile(:maps => [42], :tiles => lambda { |x, y| x == 7 }) { |x, y| PokeAccess::I18n.t(:example_shelf) }
end
```

## Puzzles

A profile keeps each place with a puzzle in its own file under `puzzles/`, listed in its manifest as `puzzles/<place>`. A
minigame stays out, and so does a screen or a map's objects that only add a line through a mechanic.

`mechanic(kind, maps, opts = {}) { ... }` declares a puzzle of kind `:state`, `:grid` or `:facing` on one map id or a
list of them, the same declaration on each. A `:state` puzzle reads watched flags, counts, phases and an info line, a
`:grid` its cells, and a `:facing` puzzle its turning statues ([Puzzles](../architecture/world-and-routes.md#puzzles)). A
map takes several with `:part => name`, each with its own win, line and pieces; declaring a part again replaces it. A map
that declares a mechanic speaks for itself, unless it asks otherwise with `auto`: what the core says on its own elsewhere
stays quiet there
([Puzzles with no declaration](../architecture/world-and-routes.md#puzzles-with-no-declaration)).

Where a verb takes events, `what` is an id, a range or list of ids, a pattern on the event's name or graphic, or a lambda
that tests the event as things stand. The block declares the puzzle with these verbs:

- `watch(opts)`: a watched flag, `:switch`, `:var`, `:self => [event, letter, map]` (a self switch of an event, of this map if it names none) or
  `:event => id` (on while that event is drawn), with its `:label` and its `:on` and `:off` words. A variable reads on
  from 1, or from `:from`; with `:words => {value => word}` or `:number => true` it is said by its value. With `:say => line`, that line is
  all that is said, each time the flag changes to something other than off or 0; a variable is off below its `:from`, and
  from it on each new value says the line. With `:quiet => true`, nothing is said and
  it stays out of the info key: for what only the assisted routes read. With `:assist => true`, it is said with the
  puzzle assist alone: for what the screen does not show. With `:set_by => {event => value}`, those events are controls
  that leave the flag at that value, for `controls` whose page sets it by a script of the game's or through another event.
- `controls`: the controls are the events whose page, fired by the player, writes a watched flag. The assisted plan reads a
  written variable by its value, so walls waiting for a count (`V >= 3`) and the levers that add to it are planned too.
- `auto`: keeps what the core says and lists by itself on a map with no declaration. A map keeps it only if all its
  mechanics ask for it, and what they name is listed only once.
- `obstacle(pattern, opts = {})`: the events whose graphic matches block the way, a wall while its page is not walked
  through; or `{:tile => id}`, `{:events => what}` or `{:named => pattern}` for those drawn with a tile, picked by id or by
  their own name. With `:moving => true` the obstacle moves, sounds as a trap, stays out of the list and,
  if its touch sends the player elsewhere, is no exit either. `:label` names what the entry takes, said with its side as the
  player comes beside it; with none, what moves is a moving trap and a wall an obstacle.
- `name(what, label, opts = {})`: names events in every list, and lists them in the puzzles category while they are drawn
  or their page can run, with no graphic too. `:numbered => true` adds `:n`, their place in reading order, to the label's
  interpolations; a lambda with one parameter gives the label of each, asked each time it is read, so it can follow the flags
  and the assist, and one that answers nil leaves the event its own name meanwhile; `:grouped => true` lists touching
  events of one name as one target, on the middle one, controls too (rows of force fields, not a row of cans each to be
  checked); `:assist => true`, with the puzzle assist alone, a control going by its flag's label without it and an obstacle
  untold beside the player; `:when`, a test given the event for while it is listed, a wall too (`false`: never, a name for
  the other lists alone).
- `not_control(what)`: events the core should not take for silent controls, with `auto`: what only starts a scene.
- `hide(what, opts = {})`: leaves events out of the lists and the sonar; `:assist => true`, with the puzzle assist alone;
  `:when`, a test given the event for while they stay out (`false`: never).
- `avoid(what, opts = {})`: events a walk keeps off while there is another way: floor that changes the puzzle when stepped
  on, though no wall reads it. Every tile of a wide event is kept off. A walk that ends on one still goes. `what` may be a
  lambda given the event, asked as each walk is planned (floor that punishes at some values of a variable only).
  `:assist => true`, with the puzzle assist alone.
- `count(label, opts = {})`: a count said as "label: n of total" as it grows and in the info key's line: of `:value` (a lambda), `:var` (less
  `:from`), `:flags`, `:switches => ids` or `:selfs => [ids, letter, map]`, out of `:of` (by default, how many flags). As it
  falls, `:reset` is said with it: a line, or the core's, that the puzzle starts over; `""`, the count alone, where a piece
  can leave its place without the rest; `false`, nothing. `:announce => false` leaves it to the info
  key, `:hide_zero` leaves out a count of 0, `:assist` asks for the assist.
- `sent_back(label, opts = {})`: says why the game moved the player, for a move that lands in `:to` and leaves from
  `:from` (each `[x, y]` or `[x0, x1, y0, y1]`) while the event last used is among `:events`; what is left out does not
  matter. A teleport within the map, by default. With `:maps => ids`, a transfer from those maps onto this one: the event used
  goes with its map, so it takes no `:events`. With `:forced => true`, the end of a move route, in place of how far it went.
- `on_use(what, label, opts = {})`: a line said as the player uses an event, its page starting: a transcription of what it
  shows; a lambda with one parameter gets the event. `:assist => true`, with the puzzle assist alone.
- `on_reach(what, point, label, opts = {})`: a line said as an event's page gets to a point, where `on_use`'s would come too soon:
  `:choice => option` (its place in the menu, from 0, or a pattern on its words), as its branch starts; `:text => message` (its
  place among the page's Show Texts, from 0, or a pattern on its words), right after it is read. Takes what `on_use` takes.
- `answer(what, text)`: the answer an event asks for, said with the assist alone as it is used. For what its page does
  not compare: a page that compares an entry with a fixed value says it by itself.
- `entry_answer(what, *texts)`: the answers to the text entries an event opens, in the order its page asks them (one alone
  serves them all), said with the assist alone as each opens. For an entry its page compares with several texts, or takes in
  more than one way; one compared with a single text is answered by the core. A lambda is asked as the entry opens.
- `right_choice(what, opts)`: the right option of the menus an event asks, a Show Command or a `\ch[...]` in its message, said
  with the assist alone as each opens, in the game's own words: the one whose branch does what `:takes` says and not what
  `:avoids` says, each `{:var => id}`, `{:switch => id}` (`{:switch => id, :to => true}` for the branch that turns it on,
  `false` off), `{:self => letter}`, `{:jumps => label}` for the branch that jumps to a label of the page (a quiz whose wrong
  answers all go to one), `:transfer`, `:battle` or `:item` (`:takes`
  may be a lambda answering one of them as things stand, or nil when no branch is right); or turns another event's self
  switch on or off by a script, `{:self => letter, :event => id, :to => true or false}`; or sets a
  variable to a value, `{:var => id, :value => number or lambda}`, adds to it, `{:var => id, :adds => true}` (a quiz whose
  wrong answers take points away), or sets it to the one another event's page takes as right,
  `{:var => id, :compared_by => event}`: the first it compares it with or, with `:moving => var`, the first whose branch writes
  that variable. What a branch does takes in the menus nested in it and what its jumps to a label run there, up to an
  exit of the event or the next menu. Nothing is said unless just one is left.
- `solved(say = nil, opts = {})`: the win. The block is its test, and `say` is what the mod says once it holds.
  `:quiet => true` leaves the win to the info key. While it holds the room's rule says no more and the info key is silent. A
  phase goes on telling what opens as it opens, for the rooms the game keeps working: its test takes the end in if it should
  stop. A puzzle the game can start over only holds while it stands solved: a wrong answer after the end brings it back.
- `hint(label)`: the hint the info key says with the puzzle assist, after the flags' line where there is one. With phases, it
  stands in for the hint of a phase with none of its own and, while no phase is live, follows how the puzzle stands where
  there is a `solved` to wait for.
- `arrival_hint(label, opts = {})`: the room's rule, for as long as the puzzle is not solved; a lambda is asked each time. It is
  said queued on arriving at the map, when descriptions are on. With `:once => true`, just the first time it says something
  since the game was started or loaded, for a room that reloads with each try: a rule that comes out empty does not spend
  it. The info key says it at every level, with the assist off and whatever `active` and the phases say, after the lines the
  map's puzzles have of their own; said alone, or after lines with no `solved`, `active` or phase to end them, the map's
  usual line follows. It gives nothing away: an answer goes in `hint`.
- `spot(opts)`: a named point for the locator, `:at => [x, y]` (or a lambda answering one as things stand) or `:event => id`, with its `:label`. `:assist => true`,
  with the puzzle assist alone; `:when`, a test for while it is listed; `:onto => true`, stood on rather than faced.
- `info`: the block answers how the puzzle stands, for the info key's line in place of the watched flags. With phases, it goes
  after the title of the live one.
- `active`: the block answers whether the puzzle has a line of its own for the info key now; its rule (`arrival_hint`) does not
  ask it.
- `way`: with the puzzle assist alone, the route to a target that the puzzle plans itself. The block gets the target
  and whether it is stood on. It answers a `Routes::Plan`, or nil to leave the target to the routes. An error in it is
  logged once, and the routes take over.
- `phase(test, opts = {})`: a phase, live while `test` holds; the first live phase is current. As it opens its title is said
  and, with the puzzle assist, its hint; with `:quiet`, neither. On arriving at the map, the hint of the phase open then is
  said queued, with the assist, and of the rest only its title with `:entry_title`. The info key says its title, how the
  puzzle stands (`info`, or the watched flags), its numbers and, with the assist, its hint; while none is live, how the puzzle
  stands if it has a `solved` to wait for. It takes `:title`, `:quiet`, `:entry_title`, `:hint` and:
  - `:again`: a lambda asked every frame; the title and the hint are said once more each time its answer changes, unless to
    nil. For a hint that turns within the phase, as when a boulder closes the way on.
  - `:progress`: a count, as `count` takes it, saying nothing unless it has `:announce` as it grows or a `:reset` as it falls.
  - `:values`: a list of `{:var, :label, :event, :words}`: what a variable holds, listed at its event and said as it
    changes, by its word in `:words` where the puzzle shows a picture rather than a number. With `:sum => true`, the info key
    adds what they come to.
  - `:spots`: a list of points while it is live, each as `spot` takes it.
  - `:hidden`: `{:events, :label, :assist}`, events listed by a label though nothing shows them; `right_way` makes one.
  - `:track`: `{:event, :label, :goal => [x0, y0, x1, y1], :goal_label, :with => {event => box}}`, a piece the player moves:
    listed, and after each move said by where it lies from the player or, with the assist, by how far it still is from the
    `:goal` box, which is listed too and has a route that pushes it in. `:with` gives the boxes of the events that move
    along with it. It is listed and said without the assist too: where several pieces look alike, the phase asks
    for the assist and a `name` lists them all without it.
- `at(x0, x1, y0, y1)`: a test for a phase, true while the player stands in that box of tiles. It also works outside
  the block, to share a box between phases.
- `right_way(*events)`: a `:hidden` for a phase, listing the events that go on, under the name the right way, with the
  puzzle assist alone. It also works outside the block.
- `cells(cols, list)`: the grid's cells in reading order, `cols` to a row.
- `lit`: the block answers whether a cell, by its index, is lit.
- `target`: the block answers the letter asked for now, as `{:name, :pattern}`, or nil.
- `tiles(what, opts = {})`: a grid of the map's events, in rows and columns as they lie: said as "row, column: state" as the
  player stands on one, listed while not `:done` (true by default), and counted in the info key's line with what lies to
  each side. The state is the event's self switch `:self` (a letter), or what the block gives for the event; `:words =>
  {state => word}`, `:label` names one in the list and `:count` the count. It is live until solved with no `active`.
- `statues(pattern, label)`: the statues' graphic and name; a lambda with one parameter gives each statue's name, given
  its event.
- `goals(map)`: the facing checked for each statue, as `{[x, y] => direction}`, or a lambda answering one as things
  stand, for a room the game takes more than one answer in.

A room of boulders pushed a tile at a time asks `PokeAccess::Puzzles::Boulders` what to say
([Rooms of boulders](../architecture/world-and-routes.md#rooms-of-boulders)). It is made with what the room is, `:goal` and
`:out` (the tiles to walk to), and as needed `:box`, `:entry`, `:starts`, `:rocks`, `:shut`, `:lets` and `:breaks`. Where the goal is
to leave boulders on some tiles, `:under` takes its place: a lambda answering those tiles and the ids of the boulders that
count, `[[[x, y], ...], [id, ...]]`. `:way`, for a room too big to search from its start, is a list of pushes known to solve
it, `[[id, x, y, direction], ...]`; its states answer at once and a search ends as it meets one. `answer` tells
`:goal`, `:out`, `:lost` or `:unsure`, with the next push and the obstacle to break before it, and `fatal` the pushes at hand
that would shut both, each `sure` or only as far as the search went. Both take `false` for what is asked every frame, as
`:again` is, and are nil then until worked out, a little each time; a phase's test asks `ready?`, true once the floor is read.
The words are the profile's, or those of `PokeAccess::RockRoom`, which Insurgence,
Uranium and Beyond DX import from `games/rocks_common/`: made with the room, what is said once its goal is open and how the
room starts again, it gives the phase, the hint and the place to push from, and asks for Strength first where the boulder
moves by it (`RockRoom.strength(tile)`, for a line of the profile's own, as Emerald's Seafoam has).

```ruby
# games/insurgence/puzzles/no_mans_land.rb (what RockRoom makes of it)
room = PokeAccess::Puzzles::Boulders.new(:box => [37, 54, 38, 40], :goal => [[37, 39]], :out => [[46, 40]], :breaks => true)
phase lambda { room.ready? }, :hint => lambda { words_for(room.answer, room.fatal) }
spot :at => lambda { (a = room.answer) && a.push && a.push.from }, :label => :ins_push_spot, :assist => true, :onto => true
```

```ruby
# games/opalo/puzzles/psychic_gym.rb
mechanic(:state, 36) do
  watch :switch => 313, :label => :op_lights,       :on => :op_lights_on, :off => :op_lights_off
  watch :switch => 314, :label => :op_lights_north, :on => :op_lights_on, :off => :op_lights_off
  arrival_hint :op_traps_hint
end
```
