module PokeAccess
  # Rejuvenation's things said by what their sheet draws, in place of the editor's notes and of names that give away what
  # the player cannot see: the Pokemon behind an encounter mark, a chest that is a mimic.
  module RejuvObjects
    # The words of a sheet, by its file name in lower case, the first match winning.
    SHEETS = [
      [/\Aobject cell/, :rjn_zygarde_cell], [/\Aobject_missingposter/, :rjn_missing_poster],
      [/\Aobject_messages/, :rjn_speech_bubble], [/\Aquestbubble_3/, :rjn_scene_mark], [/\Aquestbubble/, :rjn_quest_mark],
      [/\Aobject rift ball/, :rjn_rift_readout], [/\Aobject ball_4/, :rjn_field_readout], [/\Aobject_kiosk/, :rjn_kiosk],
      [/\Aobject_trap/, :rjn_spikes], [/\Aobject_(?:crescentjournal|books)/, :rjn_journal],
      [/\Aobject_encounters/, :rjn_encounter], [/\Aobject_(?:lift|spacedoor)/, :rjn_lift],
      [/\Aobject_elevatorwall/, :rjn_lift_wall], [/\Aobject_chest/, :loc_chest], [/\Aobject_chess(?!tower)/, :rjn_chess_piece],
      [/\Aobject_dataleak/, :rjn_data_leak], [/\Aobject_(?:tv|tvs|tvscreen|manortv|tv_1)(?:_|\z)/, :loc_sign_tv],
      [/\Aobject_timecapsule/, :rjn_time_capsule], [/\Aobject_(?:jurisdictionseal|seal)/, :rjn_seal],
      [/\Aobject_riot/, :rjn_protester], [/\Aobject_artifact/, :rjn_artifact], [/\Aobject_appliances/, :rjn_appliance],
      [/\Aobject_keyhole/, :rjn_keyhole], [/\Aobject_submarine/, :rjn_submarine],
      [/\A(?:object_(?:firelight|candlelight|ballight|lightpillar|litwindow|apartmentlights|trainlights)|streetlights|stainedglass|candlelight)/, :rjn_light],
      [/\Aobject_torch/, :rjn_torch], [/\Aobject_(?:flames|fireplace|hearth)/, :rjn_fire], [/\Aobject_smoke/, :rjn_smoke],
      [/\Aobject_soulfire/, :rjn_soul_fire], [/\Aobject_rotatepistons/, :rjn_piston],
      [/\Aobject_(?:crowd|audience|anon|banquet)/, :rjn_crowd], [/\Aobject_blackshardore/, :rjn_black_shard_ore],
      [/\A(?:object_)?karmabutterfly/, :rjn_butterfly],
      [/\Aobject_sheridanbed/, :rjn_bed], [/\Aobject_gearwall/, :rjn_gears], [/\Aobject_magiccircle/, :rjn_magic_circle],
      [/\A(?:object_(?:grandexpress|subwaytrain|gearentrain|nyctrain)|xentrain)/, :rjn_train],
      [/\A(?:yacht|object_cruiseships|object_boat)/, :rjn_ship], [/\Aobject_xenbanner/, :rjn_xen_banner],
      [/\A(?:object_whirlpool|anim_whirlwind)/, :rjn_whirl], [/\Aobject_hpbar/, :rjn_health_bar],
      [/\Aobject_xenpurgis(?:_[12])?\z/, :rjn_robot], [/\Aobject_explosives/, :rjn_explosive],
      [/\Aobject_(?:pillars|centerpillar|crystaltower|column|obelisk)(?:_|\z)/, :rjn_pillar],
      [/\Aobject_generator/, :rjn_generator], [/\A(?:object_rift|dimension\z|dimensionportal|karmadimension|ultrawormhole)/, :rjn_rift],
      [/\A(?:object_shadows|shadow\z)/, :rjn_shadow], [/\A(?:sparkle|object_sparkletp)/, :rjn_sparkle],
      [/\Ahealbell/, :rjn_healing_star], [/\Ahealing balls/, :rjn_healing_balls], [/\Aberrytree/, :loc_berry_plant],
      [/\Aobject_(?:darchlightcrystals|giantcrystal)/, :rjn_crystal], [/\Aobject crystal/, :rjn_time_crystal],
      [/\Aobject_policecars/, :rjn_police_car], [/\Aobject_spirittrees/, :rjn_ghost_tree],
      [/\Aobject_(?:trees|cherryblossom)|\Aobject tree/, :loc_cut_tree], [/\Aobject_sheridanwindow/, :loc_sign_window],
      [/\A(?:object_monitor|object_trade|object_screen|object_gdcscreen|object_obeliskmonitor)/, :rjn_screen], [/\Aobject terminal/, :rjn_terminal],
      [/\Aobject_telepad/, :rjn_telepad], [/\Aobject_soulball/, :rjn_orb], [/\Aobject envelope/, :rjn_letter],
      [/\Aobject present/, :rjn_present], [/\Aobject_(?:suitcase)/, :rjn_suitcase], [/\Aobject_shovels/, :rjn_shovel],
      [/\Aobject_gogoatpost/, :rjn_travel_post], [/\Aobject_raidbeam/, :rjn_raid_beam],
      [/\Aobject_elevatorsparks/, :rjn_sparks], [/\Aobject_(?:movieposter|manorpainting|painting|mural)/, :rjn_picture],
      [/\Aobject_(?:gate|xenpurgis_8|slidingdoor|mchngate|fences|woodengate|shutter|darchdoors|aquamarinedoor|02door|door)(?:_|\z)/, :rjn_gate],
      [/\A(?:timegeardoor|lightdoor|doors\d|object_(?:legenddoor|relicdoor\z))/, :rjn_gate],
      [/\Aobject rock/, :rjn_rock], [/\Aobject boulder/, :loc_strength_boulder], [/\Aobject_hiddentechniqueorb/, :rjn_hidden_technique],
      [/\Aobject_cauldron/, :rjn_cauldron], [/\Aobject_waterfall/, :rjn_waterfall], [/\Aobject_xenpods/, :rjn_pod],
      [/\Aobject_faketree/, :rjn_palm], [/\Aobject_gameshow/, :rjn_podium], [/\Aobject (?:tm )?ball/, :rjn_poke_ball],
      [/\Anpc_m13_1\z/, :rjn_hair]
    ]
    # The key of each sheet asked about, or nil.
    @keys = {}
    # Editor notes on a thing with no sheet of its own words.
    JUNK = /\A(?:q ?b|mf|(?:mimic\s)?cache|r2|virz2?|pushy|.*\bbackup|\d+|[tl;]\s?\d|layer.*|.*\bdupe(?:\s?\w)?|in\sthe\sbathroom|super\ssecret\.?|.*\bev|.*\(no touch\))\z/i

    # Whether an event is a thing, not someone: a sheet of things, a map tile, or nothing drawn.
    def self.thing?(ev)
      s = ev.character_name.to_s
      s.empty? || s =~ /\Aobject/i || !key_of(s).nil?
    end

    # The words' key of a sheet, or nil.
    def self.key_of(sheet)
      s = sheet.to_s.downcase
      return @keys[s] if @keys.key?(s)
      row = SHEETS.find { |re, _k| s =~ re }
      @keys[s] = row ? row[1] : nil
    end

    # An editor name of a thing as said: empty when it is a note.
    def self.clean(name)
      name.to_s =~ JUNK ? "" : name.to_s.sub(/\A(?:final|fake)\s+(?=\w)/i, "").sub(/\s+(?:real|fake)\z/i, "")
    end

    # True for an unseen door that says it is shut among what it says, as one that asks for a key, and takes no one yet.
    def self.locked?(ev)
      return false unless ev.character_name.to_s.empty? && !PokeAccess::Locator.transfers?(ev)
      list = PokeAccess.ivar(ev, :@list)
      list.is_a?(Array) && list.any? { |c| c.code == 101 && c.parameters[0].to_s =~ /\ALocked\.\s*\z/ }
    end

    # True for a tuft of the hair that blocks the ways of Xen's headquarters, some drawn by the map's own tiles.
    def self.hair?(ev)
      !(PokeAccess::RejuvNaming.opening(ev) =~ /\AThe hair seems knotted/).nil?
    end

    # What a thing is said as, or nil to leave it to the core: a map's own piece, a chest that opens, a lever, an item
    # ball, an exit and a battler keep theirs, and a Poke Ball of the story the name the editor gave what it holds.
    def self.shown_name(ev)
      key = key_of(ev.character_name) || (hair?(ev) ? :rjn_hair : nil) || (locked?(ev) ? :loc_sign_locked : nil)
      return nil if key.nil? || PokeAccess::Puzzles.piece_name(ev)
      loc = PokeAccess::Locator
      return nil if loc.container?(ev) || loc.lever?(ev) || loc.item_ball?(ev) || loc.transfer_event?(ev)
      own = loc.own_name(ev)
      return nil if loc.pc_event?(ev) || loc.trainer_named?(own) || loc.fieldmove_label(ev)
      return nil if key == :rjn_poke_ball && !loc.placeholder_name?(own)
      PokeAccess::I18n.t(key)
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  event_name { |ev| PokeAccess::RejuvObjects.shown_name(ev) }
  event_category(:people) { |ev| ev.character_name.to_s =~ /\Aobject_riot/i }
  event_category(:objects) do |ev|
    key = PokeAccess::RejuvObjects.key_of(ev.character_name)
    key ? key != :rjn_protester : PokeAccess::RejuvObjects.hair?(ev)
  end
end
