# Load order for the engine Reborn, Rejuvenation and Desolation share (no .rb): imported by the three, loaded after
# core and the plugins and before each game's own modules. A gen-6 lineage on Ruby 3.1 that keeps its data in a
# $cache, whose data provider (data_rv) comes first.
{
  :modules => %w[
    data_rv
    sexes_rv
    battle_shown_rv
    inspect_rv
    battle_marks_rv
    battle_exp_rv
    battle_targets_rv
    fight_menu_rv
    randomizer_rv
    storage_rv
    party_rv
    summary_rv
    trainer_card_rv
    save_panel_rv
    own_voice_rv
    text_paste_rv
    field_notes_rv
    time_weather_rv
    dex_forms_rv
    jukebox_rv
    move_restorer_rv
    region_map_rv
    slot_machine_rv
    voltorb_flip_rv
    move_tutor_rv
    bag_machines_rv
    passwords_rv
    passability_rv
    conveyors_rv
    terrain_rv
    field_moves_rv
    autorun_rv
    controls_window_rv
    options_rv
  ]
}
