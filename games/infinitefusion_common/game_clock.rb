# Both games keep a clock of their own (UnrealTime: a minute of the game for each second played), painted with the day of
# the week on the sign the menu opens with (Scene_Map#showLocationWindow): the field key says the two as that sign writes
# them.
PokeAccess::Game.define("infinitefusion_common") do
  override("PokeAccess::Battle", :clock_text) do |_mod, _original, _args|
    [pbGetTimeNow.strftime(_INTL("%I:%M %p")), getDayOfTheWeekName].join(", ")
  end
end
