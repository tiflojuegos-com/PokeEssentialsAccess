module PokeAccess
  # The "back from a submenu" signal for menus whose entries run inline in their own loop, where nothing repaints the
  # focused option on return. Seams: pbFadeOutIn, pbMessage, pbConfirmMessage and any declared with bare / bare_fn;
  # they nest, and only the outermost exit fires the listeners. A screen with a loop of its own, which may itself run
  # inside a fade, is held with over instead.
  module MenuReturn
    @listeners = []
    @depth = 0
    @again = nil
    @open = 0
    @closed = false

    # Registers a block for the outermost return; it must check its own menu is open, since any fade fires it.
    def self.on_return(&blk); @listeners.push(blk) if blk; end

    def self.enter!
      @depth += 1
      @open += 1
    end

    # param announce false for a subscreen after which the menu closes
    def self.leave!(announce = true)
      @depth = [@depth - 1, 0].max
      @open = [@open - 1, 0].max
      @closed = true if @open == 0
      fire if announce && @depth == 0
    end

    # Runs a screen's own loop, the block: once what it opened has closed and the loop goes on, again is called, on that
    # frame and before its readers' polls. What opened the screen is counted apart, and is as it was once the block ends.
    # param again called with no arguments
    def self.over(again)
      outer = [@again, @open, @closed]
      @again = again
      @open = 0
      @closed = false
      yield
    ensure
      @again, @open, @closed = outer
    end

    # One pulse of the loop held, which is back on the keys when nothing it opened is up.
    def self.tick
      return unless @again && @closed && @open == 0
      @closed = false
      @again.call
    end

    # Zeroes the nesting on a menu's open, in case a subscreen left through a throw.
    def self.reset_nesting; @depth = 0; end

    def self.fire
      @listeners.each do |l|
        begin
          l.call
        rescue StandardError => e
          PokeAccess.log_once("menu_return", e)
        end
      end
    end

    # Declares a method whose call is a whole subscreen, opened without the three seams, as a return seam.
    # param opts :closes => true when the menu closes after it: its dialogues still nest, and its end is silent
    def self.bare(cname, meth, opts = {})
      closes = opts[:closes]
      hook_opts = opts.reject { |k, _v| k == :closes }
      PokeAccess::Hooks.around_hook(cname, meth, hook_opts) do |_s, nxt, _a|
        enter!
        begin
          nxt.call
        ensure
          leave!(!closes)
        end
      end
    end

    # The same for a global function that runs a whole screen (pbQuestlog and its kind).
    def self.bare_fn(fn)
      PokeAccess::Hooks.wrap_kernel(fn, "menu_return_#{fn}", :around) do |_args, nxt|
        enter!
        begin
          nxt.call
        ensure
          leave!
        end
      end
    end

    # Declares a global function that holds the keys over a screen without being a return of its own, as a wait or a
    # panel: a loop held with over is not back on them while it runs.
    def self.busy_fn(fn)
      PokeAccess::Hooks.wrap_kernel(fn, "menu_return_busy_#{fn}", :around) do |_args, nxt|
        @open += 1
        begin
          nxt.call
        ensure
          @open = [@open - 1, 0].max
        end
      end
    end
  end
end

%w[pbFadeOutIn pbMessage pbConfirmMessage].each { |fn| PokeAccess::MenuReturn.bare_fn(fn) }
%w[pbWait pbTopRightWindow].each { |fn| PokeAccess::MenuReturn.busy_fn(fn) }

PokeAccess::Frame.each_pulse { PokeAccess::MenuReturn.tick }
