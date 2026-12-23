# Edas' cellar of Pueblo Dominus (map 141) in the Amber chapter: Karl's scene (event 3) asks five questions, each right
# answer a point more in variable 103 and each wrong one a point less, as the applause and the buzzer tell. Two points or more
# win a reward at the end of the scene, and nothing else hangs on them. The assist says each right answer.
PokeAccess::Game.define("edas") do
  mechanic(:state, 141) do
    auto
    right_choice 3, :takes => { :var => 103, :adds => true }
  end
end
