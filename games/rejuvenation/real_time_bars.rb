module PokeAccess
  # The bars of Rejuvenation's real-time battles and boss duels (Map569, Map136, Map645, Map193): each is a map event
  # with a page a step, its graphic one fill more, the page held by a variable threshold (V610 your health, V611 the
  # foe's, V820 and V821 the gauges, V825 and V826 the ultimates). A bar's fill is the steps up to its page, of all its
  # steps on its own variable; a page with no threshold above 0 is the empty bar, and a page held by another variable
  # leaves the bar unread. Health and ultimates are said as they change, cutting in, the bars that moved in a frame
  # together; the gauges, which fill by themselves several times a second, only once full, queued behind. What they
  # show on entering the map is kept unsaid.
  module RejuvBars
    # Map => [[event, the bar's name key]].
    BARS = {
      569 => [[6, :rj_bar_you_hp], [7, :rj_bar_foe_hp], [8, :rj_bar_you_gauge], [10, :rj_bar_foe_gauge],
              [72, :rj_bar_you_ult], [73, :rj_bar_foe_ult]],
      645 => [[130, :rj_bar_you_hp], [138, :rj_bar_foe_hp], [131, :rj_bar_you_ult]],
      193 => [[27, :rj_bar_you_hp], [26, :rj_bar_foe_hp]],
      136 => [[111, :rj_bar_you_ult]]
    }

    # The gauges, which fill by themselves: said once full, queued behind the rest.
    GAUGES = [:rj_bar_you_gauge, :rj_bar_foe_gauge]

    @levels = {}

    # Whether a page is a step of its bar: held by a variable at a threshold above 0.
    def self.step?(page)
      c = (page.condition rescue nil)
      c ? ((c.variable_valid rescue false) && c.variable_value.to_i > 0) : false
    end

    # The pages of a bar that are its steps: those held by the variable most of its stepping pages wait on, so that a
    # page of the event waiting on something else (Map645's, after the battle) is no step.
    def self.steps(pages)
      stepping = pages.select { |p| step?(p) }
      ids = stepping.map { |p| p.condition.variable_id }
      var = ids.max_by { |v| ids.select { |w| w == v }.length }
      stepping.select { |p| p.condition.variable_id == var }
    end

    # A bar event's fill as [steps shown, steps in all]; none shown while no page is active, and nil while a page held
    # by another variable is (the scene after Map645's battle).
    def self.level(ev)
      pages = Array((PokeAccess.ivar(ev, :@event).pages rescue nil))
      own = steps(pages)
      page = PokeAccess.ivar(ev, :@page)
      return nil if page && step?(page) && !own.include?(page)
      at = page ? pages.index(page) : nil
      [at ? pages[0..at].select { |p| own.include?(p) }.length : 0, own.length]
    end

    # Each frame on a map with bars: says the bars whose fill changed since the frame before.
    def self.poll
      bars = BARS[($game_map.map_id rescue nil)]
      return unless bars
      cutting = []
      queued = []
      bars.each do |id, key|
        ev = ($game_map.events[id] rescue nil)
        next unless ev
        now = level(ev)
        next if now.nil?
        was = @levels[id]
        @levels[id] = now
        next if was.nil? || was == now || (GAUGES.include?(key) && now[0] < now[1])
        line = PokeAccess::I18n.t(:rj_bar_level, :bar => PokeAccess::I18n.t(key), :n => now[0], :total => now[1])
        (GAUGES.include?(key) ? queued : cutting).push(line)
      end
      PokeAccess.speak(cutting.join(". "), true) unless cutting.empty?
      PokeAccess.speak(queued.join(". "), false) unless queued.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Forgets the fills seen, on a map change (Caches).
    def self.reset; @levels = {}; end
  end
end

PokeAccess::Caches.register(:rejuv_bars) { PokeAccess::RejuvBars.reset }

PokeAccess::Game.define("rejuvenation") do
  poll_each_frame { PokeAccess::RejuvBars.poll }
end
