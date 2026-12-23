# Dream Mountain (map 84), the sleeping girl's mission: the boulder dropped on the slime (variable 30 from 16 to 17), the
# bridge to the figure (18), the three caves of which variable 35 picks the good one (19), Antarki showing before it for a
# moment, the toothed boulders that fill the shadow at (40, 39) to open the way west, and the three balls whose centre one
# attacks.
module PokeAccess
  # What the mountain's hints read from the game.
  module UraniumDreamMountain
    # Variable 30, the mission's step.
    def self.step
      $game_variables[30].to_i
    end

    # Whether an event's self switch is on.
    def self.on?(event, letter = "A")
      $game_self_switches[[84, event, letter]] ? true : false
    end

    # Whether the shadow at (40, 39), the way west, is already covered.
    def self.covered?
      on?(51)
    end

    # Whether the mountain has nothing left to work out: the shadow covered and the ball beaten, or the mission over.
    def self.over?
      $game_switches[139] || (step >= 20 && covered? && on?(58, "C")) ? true : false
    end

    # The good cave counted from the left, as the cave hint says it.
    def self.cave_hint
      [:ura_po_dm_hint_cave, { :n => $game_variables[35].to_i + 1 }]
    end

    # Whether the slime is what is left to do: no boulder has fallen on it.
    def self.slime?
      step < 17 && slime.left? && !over?
    end

    # Whether the shadow is what is left to do.
    def self.shadow?
      step >= 20 && !covered? && !over?
    end

    # The boulders for the slime: either of two may fall on it. The row at y 72 puts them back as it is walked on.
    def self.slime
      row = (16..19).map { |x| [x, 72] }
      @slime ||= PokeAccess::UraniumHoles.new(84, { :box => [12, 33, 59, 78], :entry => [18, 77], :out => row },
                                              { 19 => [[32, 64], [6, 2]] }, [[100, [19]], [17, [19]]])
    end

    # The toothed boulders for the shadow at (40, 39): the near one or, once that is lost in the other shadow, the far one.
    def self.teeth
      @teeth ||= PokeAccess::UraniumHoles.new(84, { :box => [36, 70, 6, 51], :entry => [57, 41], :out => [[58, 40]] },
                                              { 51 => [[40, 39], [4, 6]] }, [[49, [51]], [50, [51]]], 52 => [40, 36])
    end
  end
end

PokeAccess::Game.define("uranium") do
  mission = PokeAccess::UraniumDreamMountain

  mechanic(:state, 84) do
    auto
    arrival_hint :ura_po_dm_rule, :once => true
    name [49, 50, 97, 103, 131], :ura_po_dm_teeth
    [[42, 126, :ura_po_dm_cave_1], [43, 127, :ura_po_dm_cave_2], [44, 128, :ura_po_dm_cave_3]].each do |cave, antarki, label|
      name cave, label
      watch :event => antarki, :as => "antarki", :say => lambda { [:ura_po_dm_antarki, { :cave => PokeAccess::I18n.t(label) }] }
    end
    name 58, :ura_po_dm_mimic, :assist => true
    solved(nil, :quiet => true) { mission.over? }
    rocks = [PokeAccess::RockRoom.new(mission.slime, "", :ura_po_dm_slime_again) { mission.slime? },
             PokeAccess::RockRoom.new(mission.teeth, "", :ura_po_dm_hint_again) { mission.shadow? }]
    rocks.each do |room|
      spot room.spot
      phase(*room.phase)
    end
    phase lambda { mission.step == 17 }, :quiet => true, :hint => :ura_po_dm_hint_bridge
    phase lambda { mission.step == 18 }, :quiet => true, :hint => :ura_po_dm_hint_figure
    phase lambda { mission.step == 19 }, :quiet => true, :hint => lambda { mission.cave_hint }
    phase lambda { mission.step >= 20 && mission.covered? }, :quiet => true, :hint => :ura_po_dm_hint_mimic
    hint lambda { PokeAccess.sentences(rocks.map { |room| room.hint.call }) }
  end
end
