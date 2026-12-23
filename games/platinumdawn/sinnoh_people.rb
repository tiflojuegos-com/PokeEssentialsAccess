# Who some events of Platinum Dawn's Sinnoh are where the editor name gives away what the game hides or says something
# else: Jessie signed up for the Grand Festival as Jessilina, Ash offering a trade, the guide of Hearthome's gym on the
# pages Ash does not stand in his place, Veilstone's gym doorman as Dawn and the note of where everyone went in Johanna's
# house.
PokeAccess::Game.define("platinumdawn") do
  speaker = lambda { |ev| PokeAccess::Locator.text_speaker(ev) }
  name_event(speaker, :map => 591, :event => 102, :sprite => "trchar006", :editor => "Jessie")
  name_event(speaker, :map => 562, :event => 23, :sprite => "trchar000_3")
  name_event(:loc_person, :map => 551, :event => 34, :sprite => "NPC 15")
  name_event(:loc_person, :map => 574, :event => 10, :sprite => "NPC 15", :editor => "Dawn")
  name_event(:loc_sign, :map => 514, :event => 17, :editor => "Places")
end
