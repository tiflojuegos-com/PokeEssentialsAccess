# The editor names Platinum Dawn's Sinnoh maps get wrong: Zoey under others' names, Veilstone's gym doorman as Dawn,
# six Pokemon named after the Stantler they were copied from. "Pokemon", "Encounter Pokemon" (misspelt or not) and
# "Ball" name nobody: such an event is said as one left unnamed, a Pokemon by its sprite.
module PokeAccess
  module PlatinumDawnEvents
    # The editor names that stand in for a name.
    FILLER = /\A(?:pok.{1,2}mon|encou?n?ter pok.{1,2}mon|ball)\z/i
    # [map, event, sprite] of the Pokemon named Stantler that wear another species.
    STANTLERS = [[563, 29, "SPINDA"], [594, 26, "SKITTY"], [594, 27, "WAILORD"], [594, 28, "SLOWKING"],
                 [625, 22, "ABSOL"], [632, 43, "SMEARGLE"]]
  end
end

PokeAccess::Game.define("platinumdawn") do
  name_event(:pd_zoey, :map => 538, :event => 112, :sprite => "trchar242", :editor => "Johanna")
  name_event(:pd_zoey, :map => 630, :event => 26, :sprite => "trchar242", :editor => "Barry")
  name_event(:loc_person, :map => 574, :event => 10, :sprite => "NPC 15", :editor => "Dawn")
  PokeAccess::PlatinumDawnEvents::STANTLERS.each do |map, id, sheet|
    name_event(lambda { |ev| PokeAccess::Locator.sprite_species_named(ev.character_name) },
               :map => map, :event => id, :sprite => sheet, :editor => "Stantler")
  end
  override("PokeAccess::Locator", :placeholder_name?) do |_mod, original, args|
    args[0].to_s =~ PokeAccess::PlatinumDawnEvents::FILLER ? true : original.call
  end
end
