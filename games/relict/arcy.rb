# The Destiny Tower roguelike's graphic-only state (ArcyGame): the floor card, the Arceus quiz's hearts and clue
# board, the plate delivery, the dungeon map's mode and the starter's presentation.
module PokeAccess
  module RelictArcy
    # Runs a scene's setup, which is its whole presentation, handing the block each text as drawFormattedTextEx paints
    # it (painted) with its number, counted from one.
    def self.presenting(setup, &say)
      kept = @say
      @say = say
      @page = 0
      setup.call
    ensure
      @say = kept
    end

    # A text painted while a scene presents itself.
    def self.painted(text)
      return unless @say
      @page += 1
      @say.call(text.to_s, @page)
    end

    # The floor card: its lines as painted.
    def self.floor(text)
      line = text.split(/\n+/).map { |l| PokeAccess.clean(l) }.reject { |l| l.empty? }.join(", ")
      PokeAccess.speak(line, true) unless line.empty?
    end

    # A page of the plate handed over: the inscription in Unown letters, with what they spell where no page follows to
    # tell it, then, where the scene translates it, what it reads, as the game writes it before the page's font takes
    # its accents.
    def self.plate(scene, plate, page)
      line = PokeAccess.clean(Array(scene.pick_plate_descriptions(plate))[0].to_s)
      if page == 1
        told = line.empty? || PokeAccess.ivar(scene, :@translate)
        line = told ? PokeAccess::I18n.t(:rel_plate_unown) : PokeAccess::I18n.t(:rel_plate_unown_text, :text => line)
      end
      PokeAccess.speak(line, true) unless line.empty?
    end

    # Announces the dungeon map's mode after AUX1 switches it ($layoutStage: 0 small, 1 large, 2 hidden).
    def self.layout(_scene)
      st = ($layoutStage.to_i rescue nil)
      return if st.nil?
      key = [:rel_map_small, :rel_map_large, :rel_map_off][st] || :rel_map_small
      PokeAccess.speak(PokeAccess::I18n.t(key), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The starter's presentation (ShowStarterPokemon): its help line naming the Pokemon, queued as main_loop waits,
    # and the shiny its sprite shows, from the Pokemon kept as the scene was built.
    def self.starter(scene)
      t = PokeAccess.clean((PokeAccess.sprite(scene, "helpwindow").text rescue "").to_s)
      pk = PokeAccess.ivar(scene, :@pa_starter)
      shiny = pk && PokeAccess::Party.shiny?(pk) ? PokeAccess::I18n.t(:pk_shiny_hatch) : nil
      line = [t, shiny].compact.reject { |p| p.empty? }.join(" ")
      PokeAccess.speak(line, false) unless line.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Announces the hearts left, once per change.
    def self.hearts(scene)
      n = PokeAccess.ivar(scene, :@currentlives)
      return if n.nil?
      return if PokeAccess.ivar(scene, :@pa_lives) == n
      scene.instance_variable_set(:@pa_lives, n)
      PokeAccess.speak(PokeAccess::I18n.t(:rel_lives, :n => n.to_i), false)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Keeps the clue board addTips paints (every clue so far, two to a row) for the info key while its quiz is on
    # screen, without speaking it.
    def self.board(scene, pairs)
      lines = PokeAccess::PaintCapture.lines(pairs)
      return if lines.empty?
      @board = [scene, lines.join(" ")]
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The clue board while its quiz's viewport is live, else nil: the info key's line over the map (Info.map_owner),
    # whose frames run under the quiz's messages.
    def self.board_text
      scene, text = @board
      vp = scene && PokeAccess.ivar(scene, :@viewport)
      (vp && !(vp.disposed? rescue true)) ? text : nil
    end

    # Lets go of the clue board as the quiz closes.
    def self.close_board
      @board = nil
    end
  end
end

PokeAccess::Game.define("relict") do
  kernel("drawFormattedTextEx", :before) { |args, _r| PokeAccess::RelictArcy.painted(args[4]) }
  around("NextFloor", :setup) do |_s, nxt, _a|
    PokeAccess::RelictArcy.presenting(nxt) { |text, _page| PokeAccess::RelictArcy.floor(text) }
  end
  after("ArcyContest", :updateHearts) { |s, _r, _a| PokeAccess::RelictArcy.hearts(s) }
  before("ArcyContest", :pick_question) { |s, _a| PokeAccess::RelictArcy.hearts(s) }
  on_paint("ArcyContest", :addTips) { |s, rows, _a| PokeAccess::RelictArcy.board(s, rows) }
  before("ArcyContest", :dispose) { |_s, _a| PokeAccess::RelictArcy.close_board }
  PokeAccess::Info.map_owner(:relict_board) { PokeAccess::RelictArcy.board_text }
  around("GivePlateMessage", :setup) do |s, nxt, args|
    PokeAccess::RelictArcy.presenting(nxt) { |_text, page| PokeAccess::RelictArcy.plate(s, args[0], page) }
  end
  kernel("rewriteDungeonLayoutAll", :after) { |_a, _r| PokeAccess::RelictArcy.layout(nil) }
  before("ShowStarterPokemon", :initialize, :optional => true) { |s, args| s.instance_variable_set(:@pa_starter, args[0]) }
  before("ShowStarterPokemon", :main_loop, :optional => true) { |s, _a| PokeAccess::RelictArcy.starter(s) }
end
