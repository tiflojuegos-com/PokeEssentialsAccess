# Solar Light's battles, apart from stock Essentials 17.2's: the bar that shows a leader's portrait and name before the
# fight (pbBattleAnimation, 0108_PField_Visuals.rb, while VS_BAR_SWITCH is on), and Amity Wind, the field effect of its own
# that is no terrain (three turns in which damaging moves fail), for the field key by its move's name, with no heading, as
# nothing of it stays on the screen.
PokeAccess::Game.define("solarlight") do
  kernel("pbBattleAnimation") do |_args, _r|
    name = $game_switches[VS_BAR_SWITCH] ? PokeAccess.clean($trainername.to_s) : ""
    PokeAccess.speak(name, false) unless name.empty?
  end

  override("PokeAccess::Battle", :field_terrain) do |mod, original, args|
    original.call
    if mod.battle.field.effects[PBEffects::AmityWind] > 0
      args[0].push(PokeAccess::Data.move_name(PokeAccess::Data.move_id(:AMITYWIND)))
    end
  end
end
