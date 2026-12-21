module PokeAccess
  # Tectonic's event names: an editor name is a list of the flags its scripts read in it (resetfollower,
  # resettrainer(4), update, stinkable, timelinked, size(2,1), DARKBLOCK, timeteleporterfake, ...) with the mapper's
  # note after a dash ("update -- flying bird"), none of them a name. The flags and the note go, so the locator names
  # the event as core does one with no name of its own (its speaker, its trainer's battle, its sheet); a trainer flag
  # leaves the stock Trainer, which names it by its battle, whatever the mapper wrote beside it ("resettrainer(4)ace",
  # "trainer(4) factory nerd 1"), and a follower(...) flag leaves nothing of the mapper's label ("imogeneAbattle --
  # follower(...)"). A Pokemon the game sets up to cry when talked to (a trainer's, which followerEventGraphicSwap puts
  # in place of the placeholder its follower(...) flag marks, or one on its own), or one a follower shows on its sheet
  # ("vespfollower", "followerAGEODUDE"), is named by its species and its trainer; a trainer the editor name gives by
  # class and name, an avatar by its species, and the objects some flags stand for by them. A PokEstate box
  # placeholder still wearing its placeholder sheet and a fake wall that still looks like wall are left out (hidden?).
  module TecNaming
    # The mapper's note: what follows a dash set apart by spaces, or one the flags before it left first.
    NOTE = /(?:\A|\s+)-{1,2}\s.*\z/
    # The flags the game's scripts read in an event's name (Game_Event and the Chasm event helpers).
    FLAGS = /(?:reset)?(?:cursed|villain|paged|randomnpc)?follower(?:pkmn|\([^)]*\))?|PHA\([^)]*\)|
             (?:distant)?trainer\s*\(\s*\d+\s*\)|distanttrainer|reset|update|stinkable|timelinked|
             darkblock(?:invert)?|timeteleporter(?:fake)?|ambushable|trippable|turnstile|sewageflip|erodable|
             passablemult|regulartone|offset|noxray|(?:outdoor|abyss|condensed)light|goldenglow|lighteffect|
             counter\s*\(\s*\d+\s*\)|reflection\s*\(\s*\d+\s*\)|sizec?\s*\(\s*\d+\s*,\s*\d+\s*\)/ix
    # The flag that marks a trainer by its sight range.
    TRAINER = /trainer\s*\(\s*\d+\s*\)/i

    # The objects an editor name's flag stands for, by the flag, and the notes that only say what the event shows (a
    # gate, a sunflower; never one that tells what it hides, as "Fake wall"): the words they are said by.
    OBJECTS = [[/candyrock/i, :tec_candy_rock], [/crystalglow/i, :tec_warp_crystal], [/pushboulder/i, :loc_big_rock],
               [/boulderhole/i, :tec_boulder_hole], [/dragoncandle/i, :tec_dragon_candle], [/newstv/i, :loc_sign_tv],
               [/\A(?:outdoor|abyss|condensed)?light(?:\(\w+\))?\z/i, :tec_light],
               [/-\s*One way gate\z/i, :tec_one_way_gate], [/-\s*Growing Sunflower\z/i, :tec_sunflower]]
    # The sheets of objects whose name no flag gives, by the sheet: the words they are said by.
    SHEETS = [[/\AObject_\w*Brazier\z/i, :tec_brazier]]
    # An item the event hands over, whose flags (a glow) name nothing.
    ITEM = /hiddenitem|\bitem\s*:/i
    # The sheet the PokEstate's box placeholders wear until the game dresses them as a Pokemon of the boxes.
    PLACEHOLDER = /\A00Overworld Placeholder\z/i
    # A fake wall, by its note and the sheet it wears while it shows as wall, and the unseen trigger beside one.
    FAKE_WALL = /-\s*Fake wall\z/i
    WALL_SHEET = /\AObject_IllusoryWall\z/i
    FAKE_TRIGGER = /-\s*Fake wall trigger\z/i
    # An avatar's sheet, zAvatar_<SPECIES> (a form's number after it).
    AVATAR = /\AzAvatar_([A-Z0-9]+)/
    # A follower's sheet, Followers/<SPECIES> or the shiny folder's (a form's number after it).
    FOLLOWER_SHEET = /\AFollowers(?: shiny)?\/([A-Z0-9]+)(?:_\d+)?\z/

    # The cry a Pokemon's live page plays (createPokemonInteractionEventPage writes it): its species.
    CRY = /Pokemon\.play_cry\(\s*:(\w+)/
    # The trainer a follower flag names (follower, cursedfollower, resetcursedfollower: (:CLASS, "Name", ...)).
    FOLLOWER = /follower\(\s*:\w+\s*,\s*"([^"]+)"/i
    # An editor name that is a trainer class and a name ("COOLTRAINER_F3 Leah").
    CLASS_AND_NAME = /\A([A-Z][A-Z0-9]*(?:_[A-Z0-9]+)*)\s+([A-Z][\w'.-]*)\z/
    # The avatar command the compiler reads in an editor name (PHA(SPECIES, ...)).
    PHA = /PHA\(\s*([A-Z][A-Z0-9_]*)/

    # A Pokemon by the cry its page plays or the sheet a follower shows (with its trainer, for a follower), a trainer
    # by the class and name its editor name gives, an avatar's species by its sheet or command, or the words for an
    # object its editor name flags; nil for any other event.
    def self.name(ev)
      mon = pokemon(ev) || follower_sheet(ev)
      return mon if mon
      own = ev.name.to_s.strip
      who = own =~ CLASS_AND_NAME ? trainer(own) : nil
      return who if who
      sp = ev.character_name.to_s =~ AVATAR || own =~ PHA ? species($1) : nil
      return sp if sp
      return nil if ev.name.to_s =~ ITEM
      hit = OBJECTS.find { |re, _k| ev.name.to_s.strip =~ re }
      hit ||= SHEETS.find { |re, _k| ev.character_name.to_s =~ re }
      hit ? PokeAccess::I18n.t(hit[1]) : nil
    end

    # The Pokemon whose cry the event's live page plays, as "Machop de Johnate" when a follower flag names its
    # trainer; nil for an event that plays none.
    def self.pokemon(ev)
      list = PokeAccess.ivar(ev, :@list)
      return nil unless list.is_a?(Array)
      sym = nil
      list.each { |c| sym ||= $1 if (c.code rescue nil) == 355 && c.parameters[0].to_s =~ CRY }
      return nil if sym.nil?
      owned(ev, species(sym) || PokeAccess::Util.capitalized(sym))
    end

    # The Pokemon a follower's sheet shows on an event its editor name marks as a follower, with its trainer; nil for
    # any other event.
    def self.follower_sheet(ev)
      return nil unless ev.name.to_s =~ /follower/i && ev.character_name.to_s =~ FOLLOWER_SHEET
      name = species($1)
      name ? owned(ev, name) : nil
    end

    # A Pokemon's name with the trainer a follower flag names ("Machop de Johnate"), or alone without one.
    def self.owned(ev, name)
      ev.name.to_s =~ FOLLOWER ? PokeAccess::I18n.t(:tec_follower_of, :pokemon => name, :trainer => $1) : name
    end

    # A species' name as the game spells it, or nil.
    def self.species(sym)
      n = (PokeAccess::Data.species_name(sym.to_sym) rescue nil)
      n.nil? || n.to_s.empty? ? nil : n.to_s
    end

    # A trainer the editor name gives by class and name: the class as the game names it, then the name; nil where the
    # game has no such class (a "PC Box" is no trainer).
    def self.trainer(own)
      own =~ CLASS_AND_NAME
      who = $2
      cls = (PokeAccess::Locator.trainer_class_name($1) rescue nil)
      cls.nil? || cls.to_s.empty? ? nil : "#{cls} #{who}"
    end

    # Whether the locator leaves the event out: a PokEstate box placeholder still wearing its placeholder sheet, a
    # fake wall while it shows as wall, by its sheet or the tile it is drawn with (once opened it shows neither and is
    # listed as what it is then), and a fake
    # wall's unseen trigger no hidden-item flag marks. A sighted player sees nothing there, or only wall.
    def self.hidden?(ev)
      n = ev.name.to_s.strip
      g = ev.character_name.to_s
      return true if n =~ /\ABoxPlaceholder/i && g =~ PLACEHOLDER
      return true if n =~ FAKE_WALL && (g =~ WALL_SHEET || (g.empty? && (ev.tile_id rescue 0).to_i > 0))
      n =~ FAKE_TRIGGER && n !~ ITEM && g.empty? ? true : false
    end

    # An own name less the game's flags and the mapper's note; "Trainer" for one whose editor name flags a trainer
    # before its note, none for one with a follower(...) flag anywhere.
    # param editor the editor name whole, before core's cleaning turns "trainer(4)" into a word
    def self.own(name, editor = name)
      return "Trainer" if editor.to_s.sub(NOTE, "") =~ TRAINER
      return "" if editor.to_s =~ FOLLOWER
      name.to_s.sub(NOTE, "").gsub(FLAGS, " ").strip.gsub(/\s{2,}/, " ")
    end
  end
end

PokeAccess::Game.define("tectonic") do
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::TecNaming.own(original.call, args[0].name)
  end
  event_name { |ev| PokeAccess::TecNaming.name(ev) }
  event_hidden { |ev| PokeAccess::TecNaming.hidden?(ev) }
end
