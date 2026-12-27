# Load order for the Soulstones 2 modules (no .rb), after core (Essentials v20.1). Its "[Edited] " Pause Menu,
# ItemFind and Encounter List UI changed only their drawing, so shared readers serve them, as essentials_deluxe
# serves its edited Essentials Deluxe and enhanced_ui_v1 its edited Enhanced UI, whose edits are in enhanced_ui; its
# edited DBK Raid Battles are read by raid_cheer, raid_den and midbattle, so dbk_enhanced_ui and dbk_battle stay out.
{
  :modules => %w[constants enhanced_ui box_picker renamed_screens tutor_net own_tts type_chart raid_cheer raid_den notices
                 quests boss_shields battle_selectors battle_belt
                 summary_ivs encounter_states encounter_cursor intro_gender bag_sort raid_adventure styled_box
                 hall_of_fame chapters showcase battle_marks battle_boxes midbattle
                 passability terrain naming region_map
                 puzzles/academy puzzles/facility_lab puzzles/forgotten_tombs puzzles/eridanus puzzles/indus
                 puzzles/field_secrets puzzles/sand_and_lava puzzles/power_plant puzzles/turnstiles
  ],
  :plugins => %w[
    voltseon_pausemenu
    item_crafting
    hatcher
    quest_ui
    bag_screen_party
    item_find
    encounter_list_ui
    multi_save
    party_showcase
    ev_allocator
    hidden_power_type
    storage_utilities
    randomizer_x
    directional_sliding
    item_radar
    essentials_deluxe
    enhanced_ui_v1
    speech_bubbles
  ]
}
