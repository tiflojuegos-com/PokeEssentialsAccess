# Soulstones 2's editor names, said by the locator as the game shows their events: an ambush by what it looks like, not by
# the Pokemon inside; notes, copy numbers and quest codes left out; a character's copies by the character; a horde or a
# soldier by the whole title they fight under; a raid den by its type's name, and whether it is empty. The bubbles over quest
# givers and sellers are said after the name of who stands under them, and scenery drawn on sheets of its own is filed as
# objects.
module PokeAccess
  module SS2Naming
    # Editor names that give away what a sighted player cannot tell, and what stands there: another editor name of the
    # same game, or a key of the profile's for a thing the editor never names.
    DISGUISES = [
      [/\AHiding Spider\z/, "Urn"],
      [/\AHiding (?:Ekans|Skorupi)\z/, "Stash"],
      [/\AHiding Glimmora\z/, "Algae Growth"],
      [/\APoochyena Hiding\z/, "Pidgey Nest"],
      [/\AAnomaly Trap\z/, "Dead Body"],
      [/\AEternatus Bone\z/, "Hollow Bone"],
      [/\A\w+ in Box\z/, "Box"],
      [/\AFire - /, "Fire"],
      [/\AStreet Light\b/, "Street Light"],
      [/\ALake Trash Trap\z/, "Lake Trash"],
      [/\ASteal\z/, "Rack"],
      [/\ATruck\b/, "Truck"],
      [/\ADeep Water\b/, "Deep Water"],
      [/\ATall Stalk Mushroom\b/, "Tall Stalk Mushroom"],
      [/\ATelepathic Pylon\b/, "Telepathic Pylon"],
      [/\AAnchor Relic\b/, "Anchor Relic"],
      [/\A(?!Final )\S+ (Crate|Plant|Flowers|Armaments|Portal|Beacon|Footprint)\z/, nil],
      [/\A(?:Buried|Fake) Treasure\z/, :ss2_name_mud],
      [/\AEvent T\.Mawile\z/, :ss2_name_scarecrow]
    ]
    # The same, by map: a species' name alone on an event with no sheet of it.
    PLACES = {
      124 => [/\AEevee\z/, "Item"],
      447 => [/\A(?:Klang|Chansey)\z/, :ss2_name_shipment],
      485 => [/\ACorrupted (?:Musharna|Porygon-Z)\z/, "Hacked Computer"],
      412 => [/\ACorrupted Musharna\z/, :ss2_name_bark]
    }
    # The editor's notes on what someone is there for, which say nothing of who they are.
    ROLE_NOTE = /\A(?:OC\ Dialogue|Story(?:\ Recruit)?|Heal\ and\ Story|Soulstone\ Aura\ and\ Cara|Test\ of\ Skill|
                   Les\ Miserables|(?:Al\ )?Family\ Affairs|To\ be\ Served|Info|Exit|Left|Right|Blocker|Blockade|
                   Barricade|No\ Trespassing|(?:Choice\ )?Trade|Gift\ egg|Karma(?:\ .*)?|Property\ Damage|Seller|Quest|CD|
                   Gauntlet|Shinify|(?:Singles|Doubles)\ results|(?:Single|Double)\ battles|Possibly\ Victoria|
                   Shore\ Cleaning|Combat\ Berry\ Giver|One-use\ Gem\ Giver|Lost\ \w+\ Quest|Eth\ ?Guild|Waypoint|
                   (?:Bulk\ Up|Gossip|Breaking\ Swipe)\ TM|Ghost\ Detector\ Kit|Fossil\ Donation|[MF])\z/x
    # Notes before and after a name: the guild's abbreviation, a gift, a scene's copy, a decoration.
    LEAD_NOTE = /\A(?:NPC|Fodder EG|Fodder|EG|Eth ?Guild|AR|Gift|Feed this|Dummy|Talking|(?:Left|Right)(?=\s+Henchman))\s+/
    TAIL_NOTE = /\s+(?:NPC|Ambience|Prop)\z/
    # Notes on a person's copy: the scene or the side they stand in.
    COPY_NOTE = /\s+(?:Story|Checkpoint|Gatekeeper|Post-Slums|Creation|Space|Time|Quest\ Giver|Triple\ Triad|left|right|
                      Left|Right|middle|-\s*Heal|[MF])\z/x
    # What a quest takes from a wild Pokemon, noted after its name.
    QUARRY_NOTE = /\s+(?:Blood|Wing|Fang|Spores|Reagent|Mineral|Feed|Soil Sample)\z/
    # A copy number, apart or stuck to the name.
    COPY_NUMBER = /\s*\d+\z/
    # The Triple Triad players' notes on their duels.
    CARD_DUEL = /\A(?:Triple Triad duel|Rechallengeable TT|Repeatable TT)\b/
    # The sheets of the anomalies, and the notes on whose they are or what they do in the scene.
    ANOMALY_SHEET = /\ATA_/
    ANOMALY_NOTE = /\b(?:Enemy|Foe|Leader)\b|\AAngelo|\AStory\z|\ABoss Anomaly\z/
    # The sheets of the fallen ("trainer_INFANTRY_M - Dead2").
    DEAD_SHEET = /\s-\sDead\d*\z/
    # The sheets someone wears.
    PERSON_SHEET = /\A(?:trainer_|trchar|NPC )/i
    # What the game's own sheets of townsfolk draw past the set they open with (Locator::REDRAWN_CROWD), by the word for
    # it: "NPC " and these.
    LOOKS = {
      :loc_look_man => %w[102 104 105 106 107 111 113 115 115_2 117 119 120 121 123 126 129 130 140 144 145 147 148 153 154
                          157 168],
      :loc_look_woman => %w[01_1 19_1 92 93 94 95 96 97 98 99 100 109 110 114 116 116_2 118 124 124_1 132 133 134 135 136
                            138 139 141 142 143 146 150 156 156_2 162 162_2 164 165_2],
      :loc_look_boy => %w[131 167], :loc_look_girl => %w[89 166], :loc_look_little_boy => %w[128],
      :loc_look_old_woman => %w[122], :loc_look_guard => %w[01_2], :loc_look_officer => %w[91],
      :loc_look_nurse => %w[16_1 127 127_2], :loc_look_captain => %w[155]
    }
    # A character's own sheet, its name last ("trainer_TIMEWARDEN_Cara").
    CHARACTER_SHEET = /\Atrainer_[A-Z0-9]+_([A-Z][a-z]+)\d*\z/
    # The sheets of things and lights the core would take for people.
    SCENERY = /\A(?:Light|Fireflies|Spotlight|Leyline\ Crystals|rock(?:[A-Z\d]|\z)|Spider\ Web|elevatorwall|Earth\ Spike|
               Sigil|Mega\ Stone)|statue/x
    # The trainer types whose title goes on in the trainer's name ("School of Water" + "Pokemon", "Libram" + "Dungeon
    # Guard").
    SPLIT_TITLES = /\A(?:POKEGANG_|INFANTRY_|ANOMALY_INFANTRY|ANOMALY_MINOR|CULTISTANOMALY_|INFESTEDCULTIST|SENTRY\d|
                      EGANOMALY_(?:M|F|Captain)\z|SPIRIT2_|PHANTOM_|PARAGON|SOULSTONE_Guard|SPECTRE_)/x
    # A trainer battle's call: its type and the trainer's name.
    BATTLE_TITLE = /TrainerBattle\.\w+\(\s*\[?\s*:([A-Za-z]\w*)\s*,\s*"([^"\\]+)"/
    # The bubbles drawn over someone: "Quest Giver" with a yellow "!", a yellow "?" or a grey "?", and "Quest Giver 2" with
    # an egg, a "$" and a glint, by the row (direction) of the sheet.
    BUBBLES = {
      "Quest Giver" => { 2 => :ss2_quest_new, 4 => :ss2_quest_ready, 6 => :ss2_quest_going },
      "Quest Giver 2" => { 4 => :ss2_mark_sale, 6 => :ss2_mark_lore }
    }
    # A raid den's sheet. Its rows for a waiting Pokemon are drawn alike, whatever waits, and only the first, an empty den's
    # (RaidDenSprite), is drawn fainter.
    DEN = /\AObject den \(/
    DEN_EMPTY = 2
    # A partner's safety net: an unseen event that does nothing by now.
    HELPER = /\APartner Trainer Backup\z/

    # The disguise an editor name falls under, as another editor name or a key, or nil.
    def self.disguise(name)
      place = PLACES[($game_map.map_id rescue nil)]
      return place[1] if place && name =~ place[0]
      hit = DISGUISES.find { |re, _as| name =~ re }
      return nil unless hit
      hit[1] || name[hit[0], 1]
    end

    # An editor name as said: a disguise's, a species' for a copy of the Pokemon its sheet shows, else less the notes;
    # empty for a note that names nobody.
    def self.own_name(name, ev)
      as = disguise(name)
      return as.is_a?(String) ? as : name if as
      sheet = ev.character_name.to_s
      return sheet =~ DEAD_SHEET ? "Dead Body" : name if PokeAccess::Locator.placeholder_name?(name)
      return anomaly_name(name) if sheet =~ ANOMALY_SHEET
      return person_name(name, sheet) if sheet =~ PERSON_SHEET
      name = name.sub(/\AKarma Garbage\z/, "Garbage").sub(/\(\d+,\d+\)\z/, "").sub(LEAD_NOTE, "").sub(TAIL_NOTE, "")
      return name.sub(COPY_NUMBER, "") if sheet =~ SCENERY
      species = sheet.empty? ? nil : PokeAccess::Locator.sprite_species_named(sheet.sub(/_(?:fe)?male\z/, ""))
      species ? pokemon_name(name, species) : name
    end

    # A Pokemon's name less a quest's note, a copy number or a note alone; the species' own where nothing else is left.
    def self.pokemon_name(name, species)
      return name if name.casecmp(species) == 0 || PokeAccess::Locator.placeholder_name?(name)
      name = name.sub("Trapped Pokemon", "Trapped #{species}").sub(COPY_NOTE, "").sub(QUARRY_NOTE, "").sub(COPY_NUMBER, "")
      name =~ ROLE_NOTE ? species : name
    end

    # An anomaly's name less whose it is; "Anomaly" alone where nothing else is left.
    def self.anomaly_name(name)
      return "Anomaly" if name =~ ANOMALY_NOTE
      name.sub(/\A(?:Boss|Fodder) /, "").sub(COPY_NUMBER, "")
    end

    # A person's name less the notes: a character's own where a note stands on their sheet, a card player's duel, the
    # guild's rank; empty for a note alone, which leaves them to their sheet.
    def self.person_name(name, sheet)
      return "Triple Triad duel" if name =~ CARD_DUEL
      bare = name.sub(COPY_NUMBER, "")
      unless bare =~ ROLE_NOTE
        bare = bare.sub(COPY_NOTE, "").sub(COPY_NUMBER, "").sub(LEAD_NOTE, "").sub(TAIL_NOTE, "").sub(COPY_NOTE, "")
      end
      who = sheet =~ CHARACTER_SHEET ? $1 : nil
      bare.empty? || bare =~ ROLE_NOTE ? who.to_s : bare
    end

    # The mod's words for an event: a disguise the editor never names, or a "Mart" whose shop a common event opens; nil
    # for any other.
    def self.worded(ev)
      name = plain_editor_name(ev)
      return PokeAccess::I18n.t(:loc_shopkeeper) if name == "Mart" && ev.character_name.to_s =~ PERSON_SHEET
      return raid_den(ev) if ev.character_name.to_s =~ DEN
      as = disguise(name)
      as.is_a?(Symbol) ? PokeAccess::I18n.t(as) : nil
    end

    # A raid den by the name the game gives its type, and that it is empty while its drawing says so.
    def self.raid_den(ev)
      type = GameData::RaidType::DATA.values.find { |r| ev.name.to_s.downcase.include?(r.event_name.downcase) }
      return nil unless type
      ev.direction == DEN_EMPTY ? "#{type.den_name}, #{PokeAccess::I18n.t(:ss2_den_empty)}" : type.den_name
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # An event's editor name less its size note, before any of these rules.
    def self.plain_editor_name(ev)
      ev.name.to_s.gsub(PokeAccess::Locator::EDITOR_NOTE_RE, " ").strip
    end

    # The whole title of the first trainer an event fights whose type is only its beginning, or nil.
    def self.full_title(ev)
      PokeAccess::Locator.script_call_find(ev) do |s|
        next nil unless s =~ BATTLE_TITLE
        type, name = $1, $2
        title = type =~ SPLIT_TITLES ? PokeAccess::Locator.trainer_class_name(type) : nil
        title ? "#{title} #{name}" : nil
      end
    end

    # The word for the bubble an event draws, or nil for one that is no bubble or shows none.
    def self.bubble(ev)
      row = BUBBLES[ev.character_name.to_s]
      row ? row[ev.direction.to_i] : nil
    end

    # Whether an event is a bubble over someone.
    def self.bubble?(ev)
      BUBBLES.key?(ev.character_name.to_s)
    end

    # The words of the bubble drawn on the tile above a target, or nil.
    def self.mark_over(target)
      return nil unless target.respond_to?(:character_name)
      over = $game_map.events.values.find { |ev| ev.x == target.x && ev.y == target.y - 1 && bubble?(ev) }
      key = over ? bubble(over) : nil
      key ? PokeAccess::I18n.t(key) : nil
    end

    # Whether an event is scenery on a sheet of its own, or a statue drawn on a Pokemon's.
    def self.scenery?(ev)
      sheet = ev.character_name.to_s
      return false if sheet.empty?
      sheet =~ SCENERY || ev.name.to_s =~ /Statue\b/ ? true : false
    end
  end
end

# The way out of Breloom's penthouse is a touch tile whose script leaves for the map a variable holds; the game's naps run
# that same script, so only the event's name tells them apart.
PokeAccess::Game.define("soulstones2") do
  override("PokeAccess::Locator", :transfer_event_uncached?) do |_mod, original, args|
    original.call || args[0].name.to_s == "Leave B9K Penthouse"
  end

  # Strangers who wear a named character's sheet.
  sheet_names("trainer_MOM" => :rv_look_woman, "trainer_DJ_MARY" => :rv_look_woman,
              "trainer_DAISY_OAK" => :if_ka_young_woman)
  PokeAccess::SS2Naming::LOOKS.each { |word, sheets| sheets.each { |n| sheet_names("NPC #{n}" => word) } }
  stock_crowd(:set => :redrawn)
  trainer_names(/\A(?:Cultist|Corsair|Bandit|Rogue|Henchman|Lazy Sailor) Trainer\z/)
  event_name { |ev| PokeAccess::SS2Naming.worded(ev) }
  event_category(:objects) { |ev| PokeAccess::SS2Naming.scenery?(ev) }
  event_hidden { |ev| PokeAccess::SS2Naming.bubble?(ev) || ev.name.to_s =~ PokeAccess::SS2Naming::HELPER }
  name_mark { |target| PokeAccess::SS2Naming.mark_over(target) }

  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::SS2Naming.own_name(original.call, args[0])
  end

  override("PokeAccess::Locator", :battle_class) do |_mod, original, args|
    PokeAccess::SS2Naming.full_title(args[0]) || original.call
  end

  # A soldier or a spirit who fights nobody goes by their name box or their sheet's own words: "Libram" or "Restless" alone
  # name nobody.
  override("PokeAccess::Locator", :sprite_trainer_class) do |_mod, original, args|
    args[0].to_s =~ /\Atrainer_(\w+)\z/ && $1 =~ PokeAccess::SS2Naming::SPLIT_TITLES ? nil : original.call
  end
end
