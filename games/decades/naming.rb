module PokeAccess
  # Pokémon Decades' editor names, said by the locator as the game shows their events: a Pokémon by the species its sheet
  # draws and filed with the people; a battle machine's character (a Gym Leader, a champion) by its class and its own
  # name, a common trainer by the class alone; those with only a role ("Quest NPC") by what their sheet shows. The borders
  # that carry a player with the No Clip Disk to an empty "Mystery Zone" show nothing and are left out.
  module DecadesNaming
    # The sheet of a Pokémon, "object_" and its species' constant, or "Object_SUNFLORA".
    SPECIES_SHEET = /\A[Oo]bject_([A-Z][A-Z0-9_]*)\z/
    # What a person's sheet starts with, the game it is drawn after ("NPC_HGSS_Lt_Surge"), and what may end it.
    SHEET_GAME = /\ANPC_[A-Z0-9]+_/
    SHEET_TAIL = /_(?:Walking|\d+)\z/
    # The editor names of who battles: Battle Paradise's battle machines and the trainers of the routes.
    TRAINER = /\ATrainer (?:V4|NPC)\z/
    # Editor names with only a role in them.
    ROLE_ONLY = /\A(?:Quest NPC|Travel NPC|Trainer Dev Cameo)\z/
    # What the editor names say more plainly as the game's own texts do.
    PLAIN = { "TVVisual" => "TV", "Story Mode Type Master" => "Type Master", "Story Mode Type Master Test" => "Type Master",
              "Story Mode Trainer Test" => "Trainer", "Quick Heal" => "Nurse" }
    # A map's borders, a tile thick, and the maps they lead to.
    BORDER = /\Asize\((?:\d+,1|1,\d+)\)\z/i
    MYSTERY_ZONE = /\AMystery Zone \d+\z/

    # An editor name as said: PLAIN's for some, and the Pokémon machines' whole ("Galar/Hisui PKMN Generator", which core
    # cuts at the slash).
    def self.own_name(name, raw)
      return raw.tr("/", " ").sub("PKMN", "Pokémon") if raw =~ /\bPKMN\b/
      PLAIN[name] || name
    end

    # The species a Pokémon's sheet draws, or nil for another sheet.
    def self.species(ev)
      ev.character_name.to_s =~ SPECIES_SHEET ? PokeAccess::Locator.sprite_species_named($1) : nil
    end

    # What the sheet of someone with only a role shows ("NPC_FRLG_Ruin_Maniac", a Ruin Maniac), or nil for anyone else.
    def self.person(ev)
      return nil unless ev.name.to_s =~ ROLE_ONLY
      sheet = ev.character_name.to_s
      sheet =~ SHEET_GAME ? PokeAccess::Locator.said_name(sheet.sub(SHEET_GAME, "").sub(SHEET_TAIL, "")) : nil
    end

    # A trainer who is a known character, by their class and their own name ("Kantoian Gym Leader Brock"), a word both
    # share said once ("Pokemon Professor Oak"); nil for a common one, and with trainers' names off.
    def self.character(ev)
      loc = PokeAccess::Locator
      return nil unless ev.name.to_s =~ TRAINER && PokeAccess::Config.name_trainers
      title = loc.battle_class(ev)
      name = loc.script_call_find(ev, loc.battle_lists(ev)) { |s| s =~ loc::BATTLE_CALL_RE ? $2 : nil }
      return nil unless title && name
      own = shown_name(ev.character_name.to_s, title, PokeAccess::Util.utf8(name).sub(/\s*\(.*\z/m, "").strip)
      own.empty? ? nil : "#{title} #{own}".sub(/\b(\w+) \1\b/, '\1')
    end

    # The name of a character their sheet shows: the words of it that the sheet's file is named by ("Iris_Champion",
    # "Lt_Surge"), else the whole of it for a sheet with nothing of the class; empty for a common sheet
    # ("Ninja_Boy", a Ninja Boy).
    def self.shown_name(sheet, title, name)
      parts = sheet.sub(SHEET_GAME, "").downcase.split("_")
      return name if letters(name) == parts.join
      drawn = name.split(" ").select { |w| parts.include?(letters(w)) }
      return drawn.join(" ") unless drawn.empty?
      squeezed = letters(title)
      parts.any? { |w| w.length > 2 && squeezed.include?(w) } ? "" : name
    end

    # A text's plain letters alone, in lower case.
    def self.letters(text)
      text.downcase.delete("^a-z")
    end

    # Whether an event is a border that leads to a Mystery Zone.
    def self.mystery_border?(ev)
      return false unless ev.character_name.to_s.empty? && ev.name.to_s =~ BORDER
      dest = PokeAccess::Locator.transfer_command_dest(ev)
      dest && PokeAccess::Locator.map_name(dest).to_s =~ MYSTERY_ZONE ? true : false
    end
  end
end

PokeAccess::Game.define("decades") do
  trainer_names(PokeAccess::DecadesNaming::TRAINER)
  name_event("Battle Paradise Warp", :map => 33, :event => 144, :editor => "Battle Paradise Warp")
  [42, 43, 48].each { |m| name_event("Battle Paradise Warp", :map => m, :event => 114, :editor => "Battle Paradise Warp") }
  event_name do |ev|
    who = PokeAccess::DecadesNaming
    who.species(ev) || who.person(ev) || who.character(ev)
  end
  event_category(:people) { |ev| !PokeAccess::DecadesNaming.species(ev).nil? }
  event_hidden { |ev| PokeAccess::DecadesNaming.mystery_border?(ev) }
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::DecadesNaming.own_name(original.call, args[0].name.to_s)
  end
end
