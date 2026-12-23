# World Frontier draws a battle's weather, terrain and altered dimensions from its first frame and swallows the messages
# that tell them (Sistema de Frente de Batalla, 001_OpeningField): each swallowed message is said, queued, as nothing
# else says what the picture shows.
PokeAccess::Game.define("worldfrontier") do
  after("FrenteOpeningFieldDisplay", :wf_skip_opening_field_display?, :optional => true) do |_battle, skipped, args|
    PokeAccess.speak_clean(args[0].to_s, false) if skipped
  end
end
