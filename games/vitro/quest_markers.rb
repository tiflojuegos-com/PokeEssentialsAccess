# What Vitro's quest marker pictures show (Graphics/Pictures/Quest Markers), which its maps ask for over some 120 events: "red"
# and "blue" are exclamation marks, "green" a green mark, "yellow" a question mark, "push" a hand over what can be pushed, and
# "boss" a yellow badge with a crown over the strong Pokemon that wait on the map.
PokeAccess::Game.define("vitro") do
  override("PokeAccess::QuestMarker", :word) do |_mod, _original, args|
    { "red" => :perseida_qm_red, "blue" => :qm_excl_blue, "yellow" => :perseida_qm_question, "green" => :perseida_qm_green,
      "push" => :perseida_qm_push, "boss" => :vitro_qm_boss }[args[0].to_s]
  end
end
