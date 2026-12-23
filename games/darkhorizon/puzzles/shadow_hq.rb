# Shadow HQ (maps 37 and 108 to 119): the three gem bases (maps 111 and 113, var 29 counts the gems set; two open map 111's
# door to the Phantom Path, three map 113's door out to the last zone), whose gems the admins of maps 116, 119 and 114 drop.
# The first is behind the door of the Nox card, in the chest of the room of boxes (map 115), the second behind the laser the
# Nova card turns off (map 118) and the third past the Phantom Path (map 112). The bases' room is reached through the laser
# of map 110 (nucleus_laser.rb), until its door to the hall is opened from inside (switch 180).
module PokeAccess
  # The room of boxes: the push due toward the chest and, once it is taken, toward the door the boxes may have shut.
  class DHBoxes
    BOX = [66, 79, 7, 15]
    DOOR = [73, 7]
    WAY_OUT = 41
    CHEST = [115, 68, "A"]
    BESIDE_CHEST = [[67, 10], [69, 10], [68, 9], [68, 11]]

    def initialize
      @chest = PokeAccess::Puzzles::Boulders.new(:box => BOX, :goal => BESIDE_CHEST, :out => [DOOR])
      @door = PokeAccess::Puzzles::Boulders.new(:box => BOX, :goal => [DOOR])
    end

    def taken?; $game_self_switches[CHEST] ? true : false; end

    # Where the room stands (Boulders::Answer), nil with the player out of it.
    def answer; room.answer; end

    # Whether the way to the chest, or once it is taken to the door, is open; nil with the player out of the room. Asked
    # frame by frame, with now false, as last known while the answer is worked out, nil before the first.
    def open?(now = true)
      return known[0] unless now
      a = answer
      a && a.state == :goal && a.push.nil?
    end

    # The push due; with no way left to the chest, that, and the push that opens the way out or how the room starts again.
    def hint
      a = answer
      return "" unless a
      return words(a.push) if a.state == :goal && a.push
      t = PokeAccess::I18n
      PokeAccess.sentences([t.t(:dh_pz_boxes_lost), a.push ? words(a.push) : t.t(:dh_pz_boxes_reset)])
    end

    # Where to stand for the push due, or nil.
    def spot
      a = answer
      a && a.push ? a.push.from : nil
    end

    # What there is to say by itself as the way to the chest is lost: whether only starting over is left; nil while it
    # stands. As last known too.
    def lost; known[1]; end

    # Whether what is left is to leave the room and come back.
    def start_over?
      a = answer
      !a.nil? && a.state != :goal && a.push.nil?
    end

    private

    def room; taken? ? @door : @chest; end

    # What open? and lost answer frame by frame.
    def known
      return @known = [] unless room.ready?
      a = room.answer(false)
      return @known || [] unless a
      @known = [a.state == :goal && a.push.nil?, a.state == :goal ? nil : a.push.nil?]
    end

    def words(push)
      dx, dy = PokeAccess::DIR_DELTA[push.dir]
      way = PokeAccess::Puzzles.offset_phrase(dx * push.n, dy * push.n)
      PokeAccess::I18n.t(:dh_pz_boxes_push, :x => push.at[0], :y => push.at[1], :way => way)
    end
  end

  module DHGems
    GEMS = { :ruby => [:RUBY, 111, 18], :sapphire => [:SAPPHIRE, 111, 19], :emerald => [:EMERALD, 113, 22] }

    # True when the gem's base holds it.
    def self.placed?(gem)
      $game_self_switches[[GEMS[gem][1], GEMS[gem][2], "A"]] ? true : false
    end

    # True when the bag holds an item.
    def self.held?(item)
      ($bag.has?(item) rescue false) ? true : false
    end

    # True when the gem is in the bag, still to be set.
    def self.ready?(gem); !placed?(gem) && held?(GEMS[gem][0]); end

    # The bases' events on a map.
    def self.bases(map)
      GEMS.values.select { |row| row[1] == map }.map { |row| row[2] }
    end

    # A base's name: with the assist, the gem it takes.
    def self.base(map, ev)
      gem = GEMS.keys.find { |g| GEMS[g][1] == map && GEMS[g][2] == ev.id }
      PokeAccess::Puzzles.assist? && gem ? "dh_pz_base_#{gem}".to_sym : :dh_pz_gem_base
    end

    # The line, asked as it is said, that a gem held is still to be set.
    def self.setting(gem)
      lambda { [:dh_pz_gem_have, { :gem => PokeAccess::I18n.t("dh_pz_gem_#{gem}".to_sym) }] }
    end
  end

  module DHHeadquarters
    ROOMS = [
      [:last_door, 37, [23, 25, 16, 22], { 4 => :emerald_base, 5 => :last_zone }],
      [:outside, 37, nil, { 3 => :hall, 6 => :west_wing, 7 => :west_lobby, 8 => :east_lobby, 9 => :east_wing }],
      [:hall, 108, [0, 24],
       { 20 => :outside, 21 => :west_lobby, 22 => :east_lobby, 23 => :far_hall, 24 => :mid_hall, 27 => :bases }],
      [:mid_hall, 108, [26, 52], { 26 => :hall, 28 => :kitchen, 29 => :store, 30 => :west_landing, 31 => :laser }],
      [:kitchen, 108, [56, 68], { 32 => :mid_hall }],
      [:store, 108, [73, 85], { 33 => :mid_hall }],
      [:far_hall, 108, [90, 115], { 25 => :hall, 34 => :dormitory, 36 => :landing, 37 => :scientist }],
      [:dormitory, 108, [119, 131], { 35 => :far_hall }],
      [:west_lobby, 109, [0, 13], { 15 => :outside, 16 => :hall, 19 => :west_stairs }],
      [:west_stairs, 109, [18, 34], { 20 => :west_lobby, 21 => :lounge_hall }],
      [:lounge_hall, 109, [39, 65], { 22 => :west_stairs, 23 => :east_stairs, 25 => :lounge }],
      [:lounge, 109, [70, 82], { 26 => :lounge_hall }],
      [:east_stairs, 109, [87, 109], { 24 => :lounge_hall, 27 => :east_lobby }],
      [:east_lobby, 109, [115, 129], { 17 => :hall, 18 => :outside, 28 => :east_stairs }],
      [:west_landing, 110, [0, 9], { 36 => :mid_hall }],
      [:landing, 110, [16, 21, 0, 10], { 37 => :far_hall }],
      [:scientist, 110, [16, 39], { 38 => :far_hall }],
      [:laser, 110, [44, 65], { 39 => :mid_hall, 40 => :bases_stairs, 41 => :medicine }],
      [:medicine, 110, [70, 79], { 42 => :laser }],
      [:bases_stairs, 111, [0, 18], { 11 => :laser, 12 => :bases, 13 => :oxygen }],
      [:oxygen, 111, [23, 35], { 14 => :bases_stairs }],
      [:bases, 111, [40, 64], { 15 => :phantom, 16 => :bases_stairs, 17 => :hall }],
      [:phantom, 112, nil, { 5 => :bases, 6 => :phantom_end }],
      [:phantom_end, 113, [0, 20], { 15 => :phantom, 18 => :emerald_base }],
      [:emerald_base, 113, [25, 47], { 16 => :last_door, 17 => :ardos_hall, 19 => :phantom_end }],
      [:ardos_hall, 113, [52, 69], { 20 => :ardos, 21 => :emerald_base }],
      [:ardos, 114, nil, { 11 => :ardos_hall }],
      [:east_wing, 115, [0, 19], { 39 => :outside, 40 => :east_hall, 42 => :nox_door }],
      [:east_hall, 115, [26, 59], { 43 => :east_wing, 44 => :boxes }],
      [:boxes, 115, [64, 80], { 41 => :east_hall }],
      [:nox_door, 115, [86, 109], { 45 => :east_wing, 46 => :lyssa }],
      [:lyssa, 116, nil, { 11 => :nox_door }],
      [:west_wing, 117, [0, 17], { 5 => :outside, 6 => :teleports }],
      [:west_hall, 117, [22, 34], { 7 => :teleports, 8 => :victor }],
      [:teleports, 118, nil, { 39 => :west_hall, 40 => :west_wing }],
      [:victor, 119, nil, { 9 => :west_hall }]
    ]

    # True once one of map 109's ways out can be taken: with the Nexus card, or already unlocked.
    def self.nexus?(ev)
      DHGems.held?(:KEY_HQ_NEXUS) || $game_self_switches[[109, ev, "A"]] ? true : false
    end

    SHUT = { [:hall, 27] => 180, [:laser, 40] => 171, [:laser, 41] => 171, [:teleports, 39] => 172,
             [:west_lobby, 15] => lambda { nexus?(15) }, [:east_lobby, 18] => lambda { nexus?(18) } }
    GOALS = {
      :card => [:scientist, 51, :dh_hq_card], :panel => [:laser, 43, :dh_hq_panel], :nox => [:boxes, 68, :dh_hq_nox],
      :ruby => [:lyssa, 12, :dh_hq_ruby], :nova => [:teleports, 54, :dh_hq_nova], :switch => [:teleports, 35, :dh_hq_switch],
      :sapphire => [:victor, 12, :dh_hq_sapphire], :cell => [:phantom_end, 28, :dh_hq_cell],
      :emerald => [:ardos, 12, :dh_hq_emerald],
      :set_ruby => [:bases, 18, DHGems.setting(:ruby)],
      :set_sapphire => [:bases, 19, DHGems.setting(:sapphire)],
      :set_emerald => [:emerald_base, 22, DHGems.setting(:emerald)], :out => [:last_door, 5, :dh_hq_out]
    }
    # The wing each map belongs to, whose errand comes first there.
    WINGS = { 115 => :to_ruby, 116 => :to_ruby, 117 => :to_sapphire, 118 => :to_sapphire, 119 => :to_sapphire }
    ERRANDS = [:to_bases, :to_ruby, :to_sapphire]
    PATH_WALKED = 215
    CELL_OPEN = 177
    CIPHER_BEATEN = 179

    # What comes next (GOALS): in the bases' room, to set the gems held; else what the wing the player is in still asks for,
    # then the others, and with both gems the bases and the way past them.
    def self.goal(room)
      return nil if $game_switches[CIPHER_BEATEN] || (room == :phantom && !$game_switches[PATH_WALKED])
      due = [:ruby, :sapphire].select { |gem| DHGems.ready?(gem) }.map { |gem| "set_#{gem}".to_sym }
      return due[0] if room == :bases && !due.empty?
      errand = ([WINGS[$game_map.map_id]] | ERRANDS).compact.map { |name| send(name) }.compact[0]
      errand || due[0] || past_the_path
    end

    # The laser before the bases' room: the card, then its panel.
    def self.to_bases
      return nil if $game_switches[171]
      DHGems.held?(:KEY_HQ_NUCLEUS) ? :panel : :card
    end

    def self.to_ruby
      return nil if DHGems.placed?(:ruby) || DHGems.held?(:RUBY)
      DHGems.held?(:KEY_HQ_NOX) || $game_self_switches[[115, 46, "A"]] ? :ruby : :nox
    end

    def self.to_sapphire
      return nil if DHGems.placed?(:sapphire) || DHGems.held?(:SAPPHIRE)
      return :sapphire if $game_switches[172]
      DHGems.held?(:KEY_HQ_NOVA) ? :switch : :nova
    end

    # Past the Phantom Path: the prisoner before whose cell the player is turned back (map 113, event 28), the Emerald, its
    # base and the door the three open.
    def self.past_the_path
      return :cell unless $game_switches[CELL_OPEN]
      return :out if DHGems.placed?(:emerald)
      DHGems.held?(:EMERALD) ? :set_emerald : :emerald
    end
  end
end

PokeAccess::Game.define("darkhorizon") do
  hq = PokeAccess::DHHeadquarters
  boxes = PokeAccess::DHBoxes.new
  steps = PokeAccess::DHWays.new(hq::ROOMS, hq::GOALS, hq::SHUT) do |room|
    room == :boxes && !boxes.open?(false) ? nil : hq.goal(room)
  end
  steps.declare(self)

  { 111 => 2, 113 => 3 }.each do |map, need|
    mechanic(:state, map) do
      auto
      name PokeAccess::DHGems.bases(map), lambda { |ev| PokeAccess::DHGems.base(map, ev) }
      watch :var => 29, :number => true, :label => :dh_pz_gems_placed
      solved { $game_variables[29] >= need }
    end
  end

  mechanic(:state, 112, :part => :fall) do
    auto
    sent_back :dh_pz_phantom_fell, :to => [9, 17]
  end

  mechanic(:state, 112, :part => :rule) do
    auto
    solved { $game_switches[215] }
    arrival_hint :dh_pz_phantom_rule, :once => true
    info { PokeAccess::DHPhantomPath.info }
    active { PokeAccess::DHPhantomPath.info ? true : false }
  end

  room = at(*PokeAccess::DHBoxes::BOX)
  mechanic(:state, 115, :part => :boxes) do
    auto
    phase lambda { PokeAccess::Puzzles.assist? && boxes.open?(false) == false }, :hint => lambda { boxes.hint },
          :again => lambda { boxes.lost },
          :spots => [{ :at => lambda { boxes.spot }, :label => :dh_pz_boxes_spot, :assist => true, :onto => true },
                     { :event => PokeAccess::DHBoxes::WAY_OUT, :label => :puzzle_right_way, :assist => true,
                       :when => lambda { boxes.start_over? } }]
    solved(lambda { PokeAccess::Puzzles.assist? && !boxes.taken? ? :dh_pz_boxes_open : "" }) { PokeAccess::Puzzles.assist? && boxes.open?(false) }
  end

  mechanic(:state, 115, :part => :rule) do
    auto
    phase lambda { room.call && !boxes.taken? }, :title => :dh_pz_boxes_rule
  end

  mechanic(:state, 118) do
    auto
    sent_back :dh_pz_wallclock, :events => [41, 42, 43, 44, 45, 46, 49, 50, 51, 52, 53, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65,
                                          66, 67, 68, 69, 70, 71, 72, 73, 74]
    name 35, :dh_pz_laser_panel
    name 37, :dh_pz_laser, :when => lambda { |_ev| !$game_switches[172] }
    phase lambda { !$game_switches[172] }, :title => :dh_pz_laser_on, :quiet => true
  end
end
