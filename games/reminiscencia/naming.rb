# Reminiscencia's events where the editor's own name misleads: townsfolk numbered "NPC3", notes the scripts and the
# mapper left on a name ("Lucius_actualizar", "PhioneGirando"), things filed as people, a disguised Pokemon or a
# challenger named before a sighted player could tell, and house doors no one opens.
module PokeAccess
  module ReminNaming
    # Who the player is or walks with: they open most talks, so an event is never named for them as its speaker.
    CAST = %w[Anthony Lucius Phione Athan Kyle]
    # The sheets of people the editor only numbers, whom their own lines name.
    FOLK = /\A(?:NPC[a-z]?\d+|Sectario)\z/
    # What a townsfolk sheet shows, for one whose lines name no one but the player.
    FOLK_LOOKS = { "NPCz1" => :rem_n_citizen_m, "NPCz2" => :rem_n_citizen_m, "NPCz3" => :rem_n_citizen_f,
                   "NPCz4" => :rem_n_girl, "NPCz5" => :rem_n_elder_f, "NPCz6" => :rem_n_citizen_f,
                   "NPCz7" => :rem_n_citizen_f, "NPCz8" => :rem_n_citizen_m, "NPCz9" => :rem_n_boy,
                   "NPCz10" => :rem_n_elder_m }
    # The dungeons' great trainers, whose name the game holds back until they give it.
    CHALLENGERS = %w[Rojo Hilda Lumeria Rivas Lomau Eva Kameron Chunleaf Lyssa Liria Gin]
    # The two travellers whose whole talk is a script call, by sheet: the switch on once they have given their name.
    MET = { "Mina" => 191, "Kin" => 267 }
    CARRIER = /\APORT\d+\z/
    # What a sheet shows, whatever the editor calls the event that wears it.
    SHEETS = { "Brillo" => :rem_o_arrow, "Bolas" => :rem_o_pearl, "molino bw2" => :rem_o_windmill,
               "Fountain" => :rem_o_fountain, "Lamparas Taberna" => :rem_o_lamp, "Waterball1" => :rem_o_waterball,
               "Fires" => :rem_o_fire, "Balloon" => :rem_o_balloon, "Balloons" => :rem_o_balloons,
               "PranaNeg" => :rem_o_prana, "PranaRojo" => :rem_o_prana, "PranaNeg_old" => :rem_o_prana_fire,
               "CofreMonedo" => :loc_chest, "CofreMonedoRaro" => :rem_o_chest_grey,
               "SudowoodoStill" => :rem_o_sapling, "OddishHiding" => :rem_o_weeds, "Bramblin" => :rem_o_tumbleweed,
               "KyleClothes" => :rem_o_clothes }
    # The swing with someone on it, by sheet.
    SWINGS = { "Luciuscolumpio" => "Lucius", "Athancolumpio" => "Athan" }
    # Editor names (lower case, no spaces) that say nothing of what is drawn there.
    OWN = { "eventooro" => :rem_o_gold, "mirrordialogue" => :rem_o_mirror, "wakeupmessage" => :rem_o_bed,
            "fantasies" => :rem_o_book, "voltorb" => :rem_o_pokeball, "pokeball" => :rem_o_pokeball,
            "heartscale" => :rem_heartscale_name, "menu" => :rem_o_food, "shadow" => :rem_o_shadow }
    # Editor names whose event is just the Pokemon on its sheet.
    PLAIN_SPECIES = %w[copper herido corfis celtayapoke]
    # Someone's name with a note stuck to it on what they do there.
    NOTED_PERSON = /\A(Anthony|Lucius|Phione|Athan|Kyle|Moira|Minos|Zaza|Fuuo|Oliver|Flint|Artica|Suine|Mahi)(?=[A-Z_\s])/
    # A character the editor cut short.
    CUT_SHORT = { "Moi" => "Moira", "Mahi" => "Mahina" }
    # The notes at the end of any other name.
    NOTE = /[\s_]*(?:actualizar|update|nowb|moveshadow|low_?priority|intro|entrada|desde playa|ending|explosion|
                  trade|asesino)\z/ix
    # Sheets that draw things, not people.
    THINGS = /\A(?:Items1|Bayas\d|Cofre\w+|Prana(?:Neg|Rojo)\w*|Hoguerita|AnilloHoopa\w+|CajaDungeon|Huevo|columpio|
                  PhioneIce|Cable|Detonador|Miasma|Cruasanes|Bolas|Brillo|molino\ bw2|Fountain|Lamparas\ Taberna|
                  Waterball\d|Fires|Balloons?|SudowoodoStill|OddishHiding|Bramblin|KyleClothes)\z/x
    DOOR = /door|puerta/i
    # The common event the ferry spots call, and the Call Common Event command.
    FERRY = 27
    CALL_COMMON = 117

    # The name for an event no puzzle names and no door of the core's: nil leaves it to core.
    def self.event_name(ev)
      locator = PokeAccess::Locator
      return nil if PokeAccess::Puzzles.piece_name(ev)
      sheet = ev.character_name.to_s
      own = locator.own_name(ev)
      return shut_door(ev) if own =~ DOOR || locator.transfer_event?(ev)
      key = thing(ev, sheet, own)
      return PokeAccess::I18n.t(key) if key
      return PokeAccess::I18n.t(:rem_o_on_swing, :name => SWINGS[sheet]) if SWINGS[sheet]
      someone(ev, sheet) || unnoted(sheet, own)
    end

    # "Locked door" for a door whose live page takes no one anywhere: the houses' owners are never home.
    def self.shut_door(ev)
      locator = PokeAccess::Locator
      return nil unless locator.own_name(ev) =~ DOOR && !locator.transfers?(ev)
      PokeAccess::I18n.t(:loc_sign_locked)
    end

    # The key of a thing: the ferry's arrow by where it leads, an editor name of OWN, else its sheet's (SHEETS); a clue
    # of Talasa's search keeps its editor name.
    def self.thing(ev, sheet, own)
      return :rem_o_boat if sheet == "Brillo" && calls_ferry?(ev)
      OWN[own.sub(/\d+\z/, "").delete(" _").downcase] || (own =~ /\Apista/i ? nil : SHEETS[sheet])
    end

    # Whether an event is a thing: its sheet draws one (THINGS), or it is a dish served on a Pokemon's sheet.
    def self.thing?(ev)
      ev.character_name.to_s =~ THINGS || PokeAccess::Locator.own_name(ev) =~ /\AMenu\d*\z/ ? true : false
    end

    def self.calls_ferry?(ev)
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) && list.any? { |c| c.code == CALL_COMMON && c.parameters[0] == FERRY }
    end

    # The name of a person by sheet: townsfolk by who their lines say speaks, else by their look; a challenger or a
    # traveller only once they have given it; the dungeons' trainers by what the game calls them; else nil.
    def self.someone(ev, sheet)
      return PokeAccess::I18n.t(:rem_n_carrier) if sheet =~ CARRIER
      live = [PokeAccess.ivar(ev, :@list)]
      if sheet =~ FOLK
        speaker(live) || speaker(PokeAccess::Locator.event_command_lists(ev)) ||
          PokeAccess::I18n.t(FOLK_LOOKS[sheet] || :loc_person)
      elsif CHALLENGERS.include?(sheet)
        speaker(live) || PokeAccess::Locator.stranger_name(sheet)
      elsif MET[sheet]
        ($game_switches[MET[sheet]] rescue false) ? sheet : PokeAccess::Locator.stranger_name(sheet)
      end
    end

    # The first name box (\tg[Name]) in the lists that is no one of the cast nor hidden ("???"), or nil.
    def self.speaker(lists)
      lists.each do |list|
        next unless list.is_a?(Array)
        list.each_with_index do |c, i|
          next unless c.code == 101 && c.parameters[0].to_s =~ PokeAccess::NAME_CODES
          next if CAST.include?($1)
          name = message(list, i) =~ PokeAccess::NAME_CODES ? PokeAccess::Util.utf8($1).strip : ""
          return name unless name.empty? || name =~ /\A\?+\z/
        end
      end
      nil
    end

    # The message that starts at list[i], in the language the game is played in.
    def self.message(list, i)
      text = list[i].parameters[0].to_s
      while list[i + 1] && list[i + 1].code == 401
        i += 1
        text = "#{text} #{list[i].parameters[0]}"
      end
      (_MAPINTL($game_map.map_id, text) rescue text)
    end

    # The editor name without its notes: a character's own name, the species drawn when the note was all there was or
    # the sheet shows the character's other form, else what is left; nil when it had none.
    def self.unnoted(sheet, own)
      locator = PokeAccess::Locator
      species = sheet.empty? ? nil : locator.sprite_species_named(sheet.sub(/Normal\z/, "").upcase)
      return species if species && PLAIN_SPECIES.include?(own.delete(" ").downcase)
      return species || CUT_SHORT[$1] || $1 if own =~ NOTED_PERSON
      return species || CUT_SHORT[own] if CUT_SHORT[own]
      bare = own
      bare = bare.sub(NOTE, "") while bare =~ NOTE
      return nil if bare == own
      bare.empty? ? (species || locator.said_name(sheet)) : locator.said_name(locator.unnumbered(bare))
    end

    # The tavern lamps' shadows and a test event left on Lilycove's beach: nothing a player comes to.
    def self.stray?(ev)
      ev.character_name.to_s == "shadowLampara" || PokeAccess::Locator.own_name(ev) == "TestingEvent"
    end
  end
end

PokeAccess::Game.define("reminiscencia") do
  event_name { |ev| PokeAccess::ReminNaming.event_name(ev) }
  event_category(:objects) { |ev| PokeAccess::ReminNaming.thing?(ev) }
  event_hidden { |ev| PokeAccess::ReminNaming.stray?(ev) }
end
