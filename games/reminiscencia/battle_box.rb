# Reminiscencia's databox draws every battler's hit points, as numbers or with the game's option a percentage of two
# decimals, and no level; the HP and info keys say the same. A boss (switch 120) has a box of its own, always battler 1's.
PokeAccess::Game.define("reminiscencia") do
  override("PokeAccess::Battle", :boss_box?) do |_mod, _original, args|
    $game_switches[120] && args[0].index == 1 ? true : false
  end
  override("PokeAccess::Battle", :shown_level) do |_mod, _original, _args|
    nil
  end
  # The box draws the types of either side; a foe's are in the foes' own line (Battle.foe_info).
  override("PokeAccess::Battle", :own_types) do |mod, _original, args|
    args[0].index.to_i.even? ? mod.types_phrase(args[0]) : []
  end
  override("PokeAccess::Battle", :shown_hp) do |mod, _original, args|
    b, remin = args[0], PokeAccess::ReminBattle
    next mod.hp_phrase(b.hp, b.totalhp, false) unless remin.percent?
    PokeAccess::I18n.t(:bt_hp_pct, :n => remin.percent_text(b.hp, b.totalhp))
  end
end
