module PokeAccess
  # The Xenpurgis towers' door signs: the icons over each door that tell what waits behind it, the three types of a
  # blessing or a kind of reward. Nothing but the drawn frame says it, so each sign is said by its icons.
  module RejuvTowerSigns
    # The types of each frame, by sheet and then by direction and pattern.
    TYPES = {
      "object_typebeacons_5" => {
        [2, 0] => [:STEEL, :ROCK, :WATER], [2, 1] => [:POISON, :FIRE, :DARK], [2, 2] => [:FLYING, :GRASS, :GROUND],
        [2, 3] => [:ICE, :NORMAL, :GHOST], [4, 0] => [:PSYCHIC, :BUG, :FIGHTING], [4, 1] => [:FAIRY, :DRAGON, :ELECTRIC]
      },
      "object_typebeacons_3" => {
        [2, 0] => [:NORMAL], [2, 1] => [:FIGHTING], [2, 2] => [:FLYING], [2, 3] => [:POISON],
        [4, 0] => [:GROUND], [4, 1] => [:ROCK], [4, 2] => [:BUG], [4, 3] => [:GHOST],
        [6, 0] => [:STEEL], [6, 1] => [:FIRE], [6, 2] => [:WATER], [6, 3] => [:GRASS],
        [8, 0] => [:ELECTRIC], [8, 1] => [:PSYCHIC], [8, 2] => [:ICE], [8, 3] => [:DRAGON]
      },
      "object_typebeacons_4" => { [2, 0] => [:DARK], [2, 1] => [:FAIRY] }
    }
    # The reward each other frame of the fourth sheet draws: a blue cross, a bag, a pile of coins, a ticket, and the
    # crowned skull of a boss.
    REWARDS = { [2, 2] => :rjn_sign_medicine, [2, 3] => :rjn_sign_items, [4, 0] => :rjn_sign_tokens,
                [4, 1] => :rjn_sign_items, [4, 2] => :rjn_sign_ticket, [4, 3] => :rjn_sign_boss }

    # What a door sign shows, or nil for another event.
    def self.name_of(ev)
      sheet = ev.character_name.to_s.downcase
      return nil unless TYPES.key?(sheet)
      frame = [ev.direction.to_i, (ev.pattern rescue 0).to_i]
      types = TYPES[sheet][frame]
      return PokeAccess::I18n.t(:rjn_sign, :what => type_words(types)) if types
      key = sheet =~ /_4\z/ ? REWARDS[frame] : nil
      key ? PokeAccess::I18n.t(:rjn_sign, :what => PokeAccess::I18n.t(key)) : nil
    end

    # The game's names of the types, listed.
    def self.type_words(types)
      types.map { |t| PokeAccess::Data.type_name(t).to_s }.join(", ")
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  event_name { |ev| PokeAccess::RejuvTowerSigns.name_of(ev) }
  event_category(:objects) { |ev| PokeAccess::RejuvTowerSigns::TYPES.key?(ev.character_name.to_s.downcase) }
end
