# Who and what Anime Chronicles' events are, where the editor's own names mislead: everyone the story names, by the
# sheet they wear; a Pokemon, by the species its sheet draws; an extra or someone in disguise, by the word for who they
# look like; what a Poke Ball on the ground holds; the events that start a scene, the vending machines, and the makers'
# leftovers, left out.
module PokeAccess
  module SlldNaming
    # Sheet, less its pose or outfit => the name the game's name boxes give who wears it.
    CHARACTERS = {
      "BWAsh" => "Ash", "BWCole" => "Cole", "BWKeira" => "Keira", "BWElla" => "Ella", "BWRodney" => "Rodney",
      "BWRick" => "Rick", "BWLeaderDamon" => "Damon", "BWDefenderHelen" => "Helen", "BWLeaderDonna" => "Donna",
      "BWDefenderVinny" => "Mr. Bella", "BWLeaderTrixie" => "Cora", "BWJames" => "James", "BWJessie" => "Jessie",
      "BWJames_Jameson" => "Mr. Jameson", "BWJessie_Jessilina" => "Jessilina", "BWLunarScarlett" => "Scarlett",
      "BWSolarBright" => "Brite", "BWProffNew" => "Prof. Pinewood"
    }
    # Sheet, less its number or pose => what an extra looks like, or its text key; townsfolk go by SolarFaces::TOWNSFOLK.
    EXTRAS = {
      "BWWorker" => :loc_look_man, "BWTao" => :loc_look_boy, "BWArtist" => "Artist", "BWFisherman" => "Fisherman",
      "BWPsychic" => "Psychic", "BWFairytaleGirl" => "Fairytale Girl", "BWBurglar" => "Burglar",
      "BWPoliceman" => "Policeman", "BWSchoolKid" => "School Kid", "BWBugCatcher" => "Bug Catcher",
      "BWPreschooler" => "Preschooler", "BWRanger" => "Pokémon Ranger", "BWGymMan" => "Gym Man", "BWLass" => "Lass",
      "BWLady" => "Lady", "BWGateway_female" => "Gateway Woman", "BWGateway_male" => "Gateway Man",
      "BWNurseryAide" => "Nursery Aide", "BWBirdKeeper" => "Birdkeeper", "BWBackpacker" => "Backpacker",
      "BWHiker" => "Hiker", "BWDoctor" => "Doctor", "BWRichboy" => "Rich Boy", "BWPunkGirl" => "Punk Girl",
      "BWPunkGuy" => "Punk Guy", "BWSolar" => "Team Solar", "BWLunar" => "Team Lunar",
      "BWLunarDerek" => :loc_look_man, "BWJessie_TL" => "Team Lunar", "BWJames_TL" => "Team Lunar",
      "BWSolarStarla" => :loc_look_woman, "BWAssistant_male" => "Scientist", "BWBreeder_female" => "Breeder",
      "pokeballs1to" => "Poké Balls", "pokeballs4to" => "Poké Balls"
    }
    # The end of a sheet's name that tells a pose, an outfit, a sex or a copy: the sheet is looked up without it.
    SHEET_TAIL = /(?:_(?:\d+|Old|poses|male\d?|female)|Male|Female|\d+)\z/
    # The end of a Pokemon's sheet that tells its sex, its colours or a pose.
    SPECIES_TAIL = /_(?:female|Shiny|s|high|swimming|poses|FLYING|\d+)\z/
    # The species one of Team Rocket's Pokemon is dressed as, at the end of its sheet.
    DISGUISE = /_(CHEETRIC|WEAKID)\z/
    # Editor names that say who an extra is: kin of someone named, or a post.
    KEPT = /\A(?:\w+'s \w+|mart man|contest woman|spectator|bag|pikachu)\z/i
    # Editor names corrected: lower case => what is said.
    SAID = { "keiras mom" => "Keira's Mom", "poiton girl" => "Elena", "twins1" => "Twins", "strawhat" => "Straw Hat",
             "phone event" => "Phone", "mossy town sing" => "Mossy Town Sign", "sign gym" => "Gym Sign",
             "alarmclock" => "Alarm Clock", "bone for throw" => "Rare Bone", "gs ball appears" => "GS Ball",
             "assistant parker" => "Parker", "doctor bob" => "Dr. Bob",
             "breeder hannah" => "Hannah", "prof oak" => "Prof. Oak", "schoolkid susie" => "School Kid Susie",
             "schoolkid rayna" => "School Kid Rayna", "schoolkid toby" => "School Kid Toby",
             "keirahouse door" => "Keira's House Door", "ella house door" => "Ella's House Door",
             "rodneyhouse door" => "Rodney's House Door", "playerhouse door" => "Cole's House Door" }
    # The gyms' doors, each with a note on where it stands.
    GYM_DOOR = /\Agym door\b/i
    # Hannah at home, and furniture the editor called by where it stands or by a word for any text, by map and event: a
    # name, or the text key of the thing.
    PLACES = { [11, 2] => "Hannah", [242, 7] => :vitro_n_wardrobe, [242, 10] => :vitro_n_wardrobe, [242, 12] => :rea_ev_bed,
               [4, 22] => :rea_ev_book, [4, 23] => :rea_ev_book, [4, 24] => :rea_ev_book, [4, 26] => :rea_ev_book,
               [39, 19] => :slld_dvds, [39, 20] => :slld_dvds }
    # The sheets of what lies on the ground, and those of things a person's sheet name would file as people.
    BALLS = /\ABW(?:Objects|Pokeball)\z/
    # The facing whose frames on a ball's sheet are stones instead.
    STONES_FACING = 6
    THINGS = /\A(?:BWObjects|BWPokeball|Move_\w+|ItemRareBone|apricorntree\d+|pokeballs\w+)\z/
    # Things drawn on the sheet of whoever leaves them, by editor name.
    LEFT_THINGS = /\A(?:bag|strawhat)\z/i
    # What core calls those who fight nobody on the minigames' maps, copies of the ones where they do.
    LOOKS = { "BWSola" => :loc_look_girl, "BWRanger_male" => "Pokémon Ranger", "BWRanger_female" => "Pokémon Ranger",
              "BWBugCatcher_male" => "Bug Catcher", "BWBugCatcher_female" => "Bug Catcher" }
    # Events that start a scene as the player walks onto them and take them elsewhere, by map.
    SCENES = { 8 => [19], 13 => [30], 370 => [66] }
    # The makers' tests and switches left on the maps, on tiles that draw nothing, by map.
    LEFTOVERS = { 16 => [26], 41 => [25], 43 => [36], 354 => [4], 366 => [13, 24, 36, 42], 370 => [101, 129] }
    # People who wait undrawn for the scene that brings them, by map.
    UNDRAWN = { 370 => [119, 120, 121, 122] }
    # The common event of the vending machines, called by the tiles in front of one.
    VENDING = 9
    CALL_COMMON = 117

    # The name for an event no puzzle names and that leads nowhere, or nil for core's own.
    def self.event_name(ev)
      return PokeAccess::I18n.t(:loc_scene_trigger) if listed?(SCENES, ev)
      return nil if PokeAccess::Puzzles.piece_name(ev) || PokeAccess::Locator.transfer_event?(ev)
      own = PokeAccess::Locator.own_name(ev)
      return nil if PokeAccess::Locator.trainer_named?(own)
      corrected(ev, own) || worn(ev, own)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The name of an event the editor names wrongly on its own account, or nil.
    def self.corrected(ev, own)
      said = SAID[own.downcase]
      return fought(ev, said) if said
      return PokeAccess::I18n.t(:slld_gym_door) if own =~ GYM_DOOR
      return PokeAccess::I18n.t(:loc_sign_vending) if vending?(ev)
      place = PLACES[[$game_map.map_id, ev.id]]
      place.is_a?(Symbol) ? PokeAccess::I18n.t(place) : place
    end

    # The name the event's sheet gives it, or nil.
    def self.worn(ev, own)
      sheet = ev.character_name.to_s
      return nil if sheet.empty?
      return fought(ev, PokeAccess::Locator.said_name(own)) if own =~ KEPT
      return ball(ev) if sheet =~ BALLS
      short = sheet.sub(SHEET_TAIL, "")
      name = CHARACTERS[sheet] || CHARACTERS[short] || EXTRAS[sheet] || EXTRAS[short]
      name ||= PokeAccess::SolarFaces::TOWNSFOLK[short.sub(/\ABW/, "")]
      return fought(ev, name.is_a?(Symbol) ? PokeAccess::I18n.t(name) : name) if name
      PokeAccess::Locator.sprite_species_named(sheet[DISGUISE, 1] || sheet.sub(SPECIES_TAIL, ""))
    end

    # A trainer's name once beaten, as core says it.
    def self.fought(ev, name)
      PokeAccess::Locator.trainer_beaten?(ev) ? PokeAccess::I18n.t(:loc_trainer_beaten, :name => name) : name
    end

    # What a ball on the ground holds, else the ball itself; nil for a stone, which keeps its own name.
    def self.ball(ev)
      item = PokeAccess::Locator.item_name(ev)
      return PokeAccess::I18n.t(:loc_object_named, :name => item) if item
      return nil if ev.direction == STONES_FACING
      PokeAccess::Data.item_id(:POKEBALL)[1].to_s
    end

    # True for a tile in front of a vending machine, whose page calls the machines' common event and nothing else.
    def self.vending?(ev)
      list = PokeAccess.ivar(ev, :@list)
      return false unless list.is_a?(Array) && ev.character_name.to_s.empty?
      calls = list.reject { |c| c.code == 0 }
      calls.length == 1 && calls[0].code == CALL_COMMON && calls[0].parameters[0] == VENDING
    end

    # True for a thing rather than a person, whatever its sheet.
    def self.thing?(ev)
      ev.character_name.to_s =~ THINGS || PokeAccess::Locator.own_name(ev) =~ LEFT_THINGS ? true : false
    end

    # True for an event a sighted player sees nothing of and that is no part of the story: a leftover, someone not drawn
    # yet, a sheet the game lacks.
    def self.unseen?(ev)
      sheet = ev.character_name.to_s
      return true if listed?(LEFTOVERS, ev)
      sheet.empty? ? listed?(UNDRAWN, ev) : !PokeAccess::Locator.sheet_file?(sheet)
    end

    # True for an event of the map shown that the table lists.
    def self.listed?(table, ev)
      (table[$game_map.map_id] || []).include?(ev.id)
    end
  end
end

PokeAccess::Game.define("slld_anime") do
  names = PokeAccess::SlldNaming
  sheet_names(names::LOOKS)
  # Terradon and Aethera, two of the game's own, wear sheets numbered as other species.
  own_named_sheets(/\A(?:348|352)\z/)
  event_name { |ev| names.event_name(ev) }
  event_hidden { |ev| names.unseen?(ev) }
  event_category(:objects) { |ev| names.thing?(ev) }
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    args[0].to_s =~ /\Atext\z/i ? true : original.call
  end
end
