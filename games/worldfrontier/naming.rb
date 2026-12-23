# World Frontier's events by what their sheets draw and what they do. Its mapper left notes in the editor names ("NPC
# recepcion", "Resultados Indis", "Tienda megapiedras" on four clerks), drew its things on sheets the locator takes for
# people, and the Battle Temple builds its own events as it runs.
module PokeAccess
  module WfNaming
    # Editor names that say nothing of who or what the event is, the temple's own included.
    NOTES = /\A(?:NPC\ (?:recepcion|inicio\ prestamo|sala\ prestamo)|Treto\ 2|Tienda\ (?:items|megapiedras)|
              Temple(?:Item|Healer|Boss))\z/x
    # What an event is, by the editor name that says it: the words to say.
    ROLES = { "Guía" => :ashen_who_guide, "Resultados Indis" => :wf_n_results }
    # The characters whose editor name lacks what the game writes theirs with.
    CHARACTERS = { "Anibal" => "Aníbal", "mananti" => "Mananti", "Barbara" => "Bárbara", "Corax" => "Córax",
                   "Guzman" => "Guzmán" }
    # The Pokemon Center's map, where Bolifacio is only known once Treto has shown it, by its story variable, and
    # Skyflyer once their gift is given.
    CENTER = 204
    STORY = 130
    TOUR_DONE = 6
    BOLIFACIO = 7
    SKYFLYER = 17
    # The clerks' shops, opened by the game's own calls.
    SHOP = /\btienda_PB_\w+/
    STORAGE = /\bopenPCStorageFromPauseMenu\b/
    TEMPLE_ITEM = /\bpbBattleTemplePickupItem\b/
    TEMPLE_HEALER = /\bpbBattleTempleHealer\b/
    TEMPLE_FIGHT = /\bpbBattleTemple(?:TrainerBattle|BossBattle)\b/
    TEMPLE_BOSS = "TempleBoss"
    TEMPLE_CLASS = /\bpbTrainerIntro\(\s*:(\w+)/
    # What a sighted player does not see as an event: the camera flashes, which jump about the stands at random, the
    # floating arrow that marks what is named beside it, and the player's double before the temple's boss.
    UNSEEN = /\A(?:OBJ_varios_2|FlechaSalida)\z/
    DOUBLE = "TempleBossStand"
    # Events with nothing to show, by [map, event]: the strip that starts the scene of Treto and the champions, whose
    # step back core takes for an exit, and the PC's screen while it is on.
    HIDDEN = [[195, 111], [CENTER, 2]]

    # An editor name as the locator takes it: empty for the mapper's notes, so that the sheet or the call names it.
    def self.own_name(name)
      n = PokeAccess::Util.utf8(name.to_s)
      n =~ NOTES ? "" : CHARACTERS[n] || n
    end

    # An event's [map, id].
    def self.place(ev)
      [PokeAccess.ivar(ev, :@map_id) || ($game_map.map_id rescue nil), ev.id]
    end

    # Whether a script call of the event's live page matches.
    def self.calls?(ev, pattern)
      list = PokeAccess.ivar(ev, :@list)
      return false unless list.is_a?(Array)
      !!PokeAccess::Locator.script_call_find(ev, [list]) { |s| s =~ pattern }
    end

    # The name of an event before core's, or nil to leave it to core.
    def self.name(ev)
      return boss_name(ev) if ev.name.to_s == TEMPLE_BOSS
      return PokeAccess::I18n.t(:loc_healing_attendant) if calls?(ev, TEMPLE_HEALER)
      role = ROLES[PokeAccess::Locator.own_name(ev)]
      role ? PokeAccess::I18n.t(role) : known(ev)
    end

    # Who is met in the Pokemon Center, a stranger until the game has said their name; nil for anyone else.
    def self.known(ev)
      map, id = place(ev)
      return nil unless map == CENTER && (id == BOLIFACIO || id == SKYFLYER)
      met = id == BOLIFACIO ? $game_variables[STORY].to_i >= TOUR_DONE : $PokemonGlobal.frente_pwt_regalo_lideres
      return PokeAccess::Locator.stranger_name(ev.character_name.to_s) unless met
      id == BOLIFACIO ? "Bolifacio" : "Skyflyer"
    end

    # The temple's boss as its battle presents them, class and name, and whether they are beaten; nil with no data.
    def self.boss_name(ev)
      info = (::BattleTemple.data[:trainers][ev.id] rescue nil)
      return nil unless info
      name = [PokeAccess::Locator.trainer_class_name(info[:trainer_type]), info[:name]].compact.join(" ")
      temple_beaten?(ev) ? PokeAccess::I18n.t(:loc_trainer_beaten, :name => name) : name
    end

    # The class of a temple trainer, which the event gives to the music of its encounter, or nil.
    def self.temple_class(ev)
      PokeAccess::Locator.script_call_find(ev) do |s|
        s =~ TEMPLE_CLASS ? PokeAccess::Locator.trainer_class_name($1) : nil
      end
    end

    # Whether the live page of a temple trainer or boss is the one their battle leaves.
    def self.temple_beaten?(ev)
      return false unless (PokeAccess.ivar(ev, :@page).condition.self_switch_valid rescue false)
      return false if calls?(ev, TEMPLE_FIGHT)
      !!PokeAccess::Locator.script_call_find(ev) { |s| s =~ TEMPLE_FIGHT }
    end

    # Whether an event is one of the unseen ones (UNSEEN, DOUBLE, HIDDEN).
    def self.unseen?(ev)
      ev.character_name.to_s =~ UNSEEN || ev.name.to_s == DOUBLE || HIDDEN.include?(place(ev)) ? true : false
    end
  end
end

PokeAccess::Game.define("worldfrontier") do
  names = PokeAccess::WfNaming
  sheet_names("NPC_Camara" => :wf_n_cameraman, "NPC_Carrito_bebe" => :wf_n_baby)
  %w[Chadou Darmaninigo Ferran Ina LR Luci Mellow Somepano Turi Yugen dpertierra kmario].each do |guest|
    sheet_names("NPC_Especial_#{guest}" => :loc_person)
  end
  sheet_names("ENTRENADOR_Ralip" => :loc_person)
  # Skyflyer among the stadium's crowd.
  name_event(:loc_person, :map => 2, :event => 260)

  { "OBJ_antorcha" => :wf_n_torch, "OBJ_Fountain" => :wf_n_fountain, "OBJ_Barco4" => :wf_n_boat,
    "OBJ_Bolamundo" => :wf_n_globe, "OBJ_foco" => :wf_n_spotlight, "OBJ_bandera_ama" => :wf_n_flag_yellow,
    "OBJ_bandera_roj" => :wf_n_flag_red, "OBJ_bandera_ver" => :wf_n_flag_green,
    "OBJ_bandera_azu" => :wf_n_flag_blue }.each do |sheet, label|
    name_event(label, :sprite => sheet, :category => :objects)
  end
  name_event(:wf_n_receptionist, :sprite => "NPC_Staff_Gym_M")

  # The hotel: the lift's doors, the player's room, the other guests' and the wardrobe.
  name_event(:wf_n_room_exit, :map => 3, :event => 2)
  name_event(:wf_n_lift_down, :map => 3, :event => 3)
  name_event(:wf_n_lift_up, :map => 3, :event => 4)
  name_event(:wf_n_own_room, :map => 3, :event => 5)
  name_event(:wf_n_other_room, :map => 3, :event => 6..10)
  name_event(:wf_n_wardrobe, :map => 3, :event => 11)

  # The Pokemon Center's clerks, all alike, by what each one offers.
  { 4 => :wf_n_clerk_edit, 5 => :wf_n_clerk_items, 6 => :wf_n_clerk_mega, 8 => :wf_n_clerk_pokemon,
    9 => :wf_n_clerk_z, 10 => :wf_n_clerk_legends, 11 => :wf_n_clerk_shiny }.each do |id, label|
    name_event(label, :map => names::CENTER, :event => id)
  end
  name_event(:wf_n_credits, :map => 205, :event => 6)

  battle_call(names::TEMPLE_FIGHT, :trainer)
  override("PokeAccess::Locator", :own_name) { |_mod, original, _args| names.own_name(original.call) }
  override("PokeAccess::Locator", :shop_event?) do |_mod, original, args|
    original.call || names.calls?(args[0], names::SHOP)
  end
  override("PokeAccess::Locator", :pc_event?) do |_mod, original, args|
    original.call || names.calls?(args[0], names::STORAGE)
  end
  override("PokeAccess::Locator", :item_ball_uncached?) do |_mod, original, args|
    original.call || names.calls?(args[0], names::TEMPLE_ITEM)
  end
  override("PokeAccess::Locator", :battle_class) do |_mod, original, args|
    original.call || names.temple_class(args[0])
  end
  override("PokeAccess::Locator", :trainer_beaten?) do |_mod, original, args|
    original.call || names.temple_beaten?(args[0])
  end
  event_name { |ev| names.name(ev) }
  event_hidden { |ev| names.unseen?(ev) }
end
