# Bastión-Cocina (map 115): each of three rooms, opened in turn as switches 198, 199 and 201 turn on, cooks a dish of two
# berries from its box (var 96 counts them) by a recipe read at its pot, drawn by var 98. The chart that tells the berries
# apart is a picture (picture_cues.rb) shown from two wall tiles of each room (events 20 to 23, 26 and 27), listed as one.
PokeAccess::Game.define("pokemon_z") do
  rooms = [[lambda { !$game_switches[198] }, 20, 28, 31,
            [[:CHERIBERRY, :SITRUSBERRY], [:ORANBERRY, :CHESTOBERRY], [:ORANBERRY, :SITRUSBERRY]]],
           [lambda { $game_switches[198] && !$game_switches[199] }, 22, 33, 36,
            [[:CHERIBERRY, :CHESTOBERRY], [:ORANBERRY, :SITRUSBERRY], [:CHERIBERRY, :SITRUSBERRY]]],
           [lambda { $game_switches[199] && !$game_switches[201] }, 26, 39, 40,
            [[:ORANBERRY, :LUMBERRY], [:SITRUSBERRY, :LUMBERRY], [:CHERIBERRY, :LUMBERRY]]]]
  name_event(:z_kitchen_chart, :map => 115, :event => [20, 22, 26])
  mechanic(:state, 115) do
    hide [21, 23, 27]
    rooms.each_with_index do |(live, chart, box, pot, answers), i|
      phase live, :title => [:z_kitchen_dish, { :n => i + 1 }], :quiet => true,
            :progress => { :var => 96, :of => 2, :label => :z_kitchen_berries, :hide_zero => true },
            :spots => [{ :event => chart, :label => :z_kitchen_chart }, { :event => box, :label => :z_kitchen_box },
                       { :event => pot, :label => :z_kitchen_pot }],
            :hint => lambda {
              a, b = answers[$game_variables[98]].map { |berry| PokeAccess::Data.item_id(berry)[1] }
              PokeAccess::I18n.t(:z_kitchen_hint, :a => a, :b => b)
            }
    end
  end
end
