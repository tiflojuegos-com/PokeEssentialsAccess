module PokeAccess
  # The own screen reader of the engine Reborn and Rejuvenation share (a global tts(text, interrupt) over $tts, plus a
  # lowercase: keyword in Rejuvenation): muted while the mod can speak, with what it is handed on a profile's screens
  # said by the mod. Nothing binds until a profile installs it; Desolation has no such reader.
  module OwnVoiceRV
    @live = []
    @only = []
    @last_frame = nil
    @cut_first = false
    @always = []
    @always_frame = nil
    @active = false
    HINT = /\bCtrl\b/

    # What $tts holds while muted: nil to whatever asks nil?, deaf to whatever is called on it.
    class Muted
      def nil?; true; end
      def method_missing(_name, *_args); nil; end
    end

    # Mutes the game's reader, but only once the mod's own voice is up: without it the game's is all there is.
    def self.mute
      return if $tts.nil?
      return unless PokeAccess.init_speech!
      $tts = Muted.new
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # A relayed screen comes up: what it hands tts is said until leave, its first line queued, or cutting in when
    # moved (a cursor's move, each its own call); only (see admits?) keeps some of its lines alone.
    def self.enter(moved = false, only = nil)
      @live.push(PokeAccess.message_depth)
      @only.push(only)
      @page = nil if only == :kept
      @last_frame = nil
      @cut_first = moved
    end

    def self.leave
      @only.pop
      @live.pop
    end

    # Whether a relayed screen's line is said: all of them; with only :interrupting, those cutting in; with only :hint,
    # its key hints while hints are said; with :kept all of them, which the info key keeps too.
    def self.admits?(only, text, interrupt)
      return interrupt if only == :interrupting
      return (text =~ HINT ? true : false) && PokeAccess::Verbosity.hints? if only == :hint
      true
    end

    # Whether one of those screens is up.
    def self.relaying?; !@live.empty?; end

    # Runs a block as one of those screens (see enter); as it is while no profile installed the relay.
    def self.relayed(moved = false, only = nil)
      return yield unless @active
      enter(moved, only)
      begin
        yield
      ensure
        leave
      end
    end

    # The lines a block hands the game's reader, kept instead of said (a text the game words only for its reader).
    def self.heard
      @heard = []
      yield
      @heard
    ensure
      @heard = nil
    end

    # The interrupt flag tts got. A Hash in its place is the keywords (tts(text, lowercase: false)), not the flag.
    def self.interrupt_flag(arg)
      (arg.nil? || arg == false || arg.is_a?(Hash)) ? false : true
    end

    # The text without the private-use placeholders the game's own tts strips (TextPlaceholders, where it has them).
    def self.speakable(text)
      t = text.to_s
      return t unless defined?(TextPlaceholders) && TextPlaceholders.respond_to?(:removeFrom)
      (TextPlaceholders.removeFrom(t) rescue t).to_s
    end

    # Says a line the game handed its reader: on a relayed screen with no message over it (the dialogue reader says
    # those), or anywhere when it matches an always pattern; the first line of a new frame cuts in, the rest queue.
    def self.relay(text, interrupt = false)
      return unless @active
      t = speakable(text)
      return if t.strip.empty?
      return @heard.push(t) if @heard
      if @live.empty?
        return unless @always.any? { |re| t =~ re }
        now = (Graphics.frame_count rescue 0)
        cut = @always_frame != now
        @always_frame = now
        PokeAccess.speak_clean(t, cut)
        return
      end
      return if PokeAccess.message_depth > @live.last
      return unless admits?(@only.last, t, interrupt)
      now = (Graphics.frame_count rescue 0)
      cut = interrupt || (@last_frame.nil? ? @cut_first : now != @last_frame)
      @last_frame = now
      PokeAccess.speak_clean(t, cut ? true : false)
      keep(t, cut) if @only.last == :kept
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Keeps a page's lines for the info key, a line that cuts in starting the page over; the profile declares the close
    # that forgets them.
    def self.keep(text, first)
      @page = [] if first || @page.nil?
      @page.push(text)
      PokeAccess::Info.set_info(:text, PokeAccess.clean(PokeAccess.sentences(@page)))
    end

    # A message the game shows after saying it itself (tts: false) while its screen is relayed: the line was just
    # said, so the dialogue reader lets it pass in silence.
    def self.said_already(args)
      opts = args.last
      return unless relaying? && opts.is_a?(Hash) && opts[:tts] == false
      PokeAccess.say_dialogue_skip(args[0].to_s)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Installs a profile's relay: mutes the game's reader, follows its tts and relays the profile's screens.
    # param screens [class name, method] pairs of the game's own screens with no reader of the mod's, a third :moved
    # on a call that moves a cursor (enter), :interrupting or :hint to say only some of its lines, or :kept (admits?)
    # param always patterns of lines said on any screen (Reborn's Blindstep coordinates)
    def self.install(screens = [], always = [])
      @active = true
      @always = always
      mute
      follow_tts
      screens.each do |cname, meth, how|
        moved = how == :moved
        only = [:interrupting, :hint, :kept].include?(how) ? how : nil
        PokeAccess::Hooks.around_hook(cname, meth, :optional => true) do |_s, nxt, _a|
          PokeAccess::OwnVoiceRV.relayed(moved, only) { nxt.call }
        end
      end
    end

    # Leaves the gen-6 nest page (PokemonNestMapScene) to a game that says its places itself: the mod's own reading of
    # it stands down, and the profile relays the page.
    def self.leave_nest_to_game
      PokeAccess::Hooks.override("PokeAccess::DexEntry", :gen6_area, :tag => "rv_own_voice") { |_m, _o, _a| nil }
    end

    # Follows the game's tts and the messages it shows after saying them; bound once, since each wrap adds a body.
    def self.follow_tts
      return if @following
      @following = true
      PokeAccess::Hooks.wrap_global("tts", "rv_own_voice_relay", :before) do |args, _r|
        PokeAccess::OwnVoiceRV.relay(args[0], PokeAccess::OwnVoiceRV.interrupt_flag(args[1]))
      end
      PokeAccess::Hooks.wrap_kernel("pbMessage", "rv_own_voice_said", :before) do |args, _r|
        PokeAccess::OwnVoiceRV.said_already(args)
      end
    end
  end
end
