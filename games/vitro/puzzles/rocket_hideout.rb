# Vitro's Rocket hideout (map 80): five Persian statues (events 1 to 5) that face down and see four tiles ahead. Whoever crosses
# one's column under it sets off the alarm, and two grunts come to fight; that statue is spent. Their eyes, the only sign of it,
# are red while they watch, dark once spent and blue with the guard off, each a column of their sheet. The sparkle on the desk
# of the first room (event 52) is a button that turns the guard off and on (switch 92); variable 20 at 20 ends it all.
module PokeAccess
  module VitroHideout
    STATUES = (1..5).to_a
    BUTTON = 52
    # The statues' eyes, by the column of the sheet their page draws.
    EYES = { 0 => :vitro_hideout_statue_blue, 1 => :vitro_hideout_statue_red, 2 => :vitro_hideout_statue_dark }

    # The statue on the way to the button, whose sight no path from the entrance avoids.
    FIRST = 2

    # The hint: the alarms and the button, and the statue nobody gets past while it still watches.
    def self.hint
      spent = $game_self_switches[[$game_map.map_id, FIRST, "A"]]
      keys = spent ? [:vitro_hideout_hint] : [:vitro_hideout_hint, :vitro_hideout_first]
      PokeAccess.sentences(keys.map { |k| PokeAccess::I18n.t(k) })
    end

    # The key of a statue's name, with its eyes.
    def self.statue(ev)
      EYES[(ev.pattern rescue nil)] || :vitro_n_persian_statue
    end
  end
end

PokeAccess::Game.define("vitro") do
  mechanic(:state, 80) do
    auto
    name PokeAccess::VitroHideout::STATUES, lambda { |ev| PokeAccess::VitroHideout.statue(ev) }
    name PokeAccess::VitroHideout::BUTTON, lambda { |_ev| PokeAccess::Puzzles.assist? ? :vitro_hideout_button : :vitro_n_sparkle }
    active { PokeAccess::Puzzles.assist? && !$game_switches[92] && $game_variables[20] < 20 }
    hint lambda { PokeAccess::VitroHideout.hint }
  end
end
