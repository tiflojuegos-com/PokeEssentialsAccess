# Nightmare's game-wide settings. Its Input is RPG Maker XP's own (0007_Input.rb), so a painted hint that names one of
# those letters is said with the key the player has now.
PokeAccess::Game.define("nightmare") do
  key_hints PokeAccess::KeyHints::RGSS_LETTERS

  # The first house names her Mom in dialogue on each page. The editor label is only a placeholder.
  event_name do |ev|
    if $game_map && $game_map.map_id == 3 && ev.id == 3 &&
       ev.name.to_s == "MOM(Placeholder)" && ev.character_name.to_s == "NPC 28"
      PokeAccess::I18n.t(:nmr_mom)
    end
  end
end
