# The game's quizzes, each menu's right option said with the assist: Bonita's Big Show in the Tower of Theolia (map 339,
# event 95), which keeps Venam until it is won by six points, Marty's in Kristiline Town (336, event 80) and the one in
# Magnolia Library (204, event 61). In the shows each question, read in full, waits for the A button and variable 1 marks
# the answer; Bonita's ninth asks one of four rules with the same words. The Night Market's guard (198, event 97) lets by who
# knows his phrase. The questions of LOOPED come back until they are answered right, so each answer goes by its question.
module PokeAccess
  module RejuvQuizzes
    # Map => [event, the words of its question, the right option].
    LOOPED = {
      99 => [[73, /What would that be/, "Culprits changed."], [77, /why did we put all three/, "To test something."]],
      141 => [[19, /That could only be/, "You turn to stone."]],
      304 => [[23, /what were your findings/, "The Library is intact."], [23, /what else have you found/, "The library is closed off."],
              [23, /\AAnything else\?/, "Gearen Tunnels."]]
    }
  end
end

PokeAccess::Game.define("rejuvenation") do
  mechanic(:state, 339, :part => :big_show) do
    auto
    right_choice 95, :takes => { :var => 1, :value => 1 }
    on_reach 95, { :text => /What rule am I thinking of/ }, :rjv_first_rule, :assist => true
  end
  mechanic(:state, 336, :part => :quiz_show) { auto; right_choice 80, :takes => { :var => 1, :value => 1 } }
  mechanic(:state, 204, :part => :quiz) { auto; right_choice 61, :takes => { :self => "A" } }
  mechanic(:state, 198, :part => :guard) { auto; right_choice 97, :takes => { :var => 429, :value => 7 } }
  PokeAccess::RejuvQuizzes::LOOPED.each do |map, questions|
    mechanic(:state, map, :part => :questions) do
      auto
      questions.each { |id, words, right| on_reach id, { :text => words }, [:puzzle_answer, { :a => right }], :assist => true }
    end
  end
end
