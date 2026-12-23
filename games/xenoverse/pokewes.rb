module PokeAccess
  # A Xenoverse screen that runs its own loop with one cursor: holds the scene while the loop runs (a stack, as the
  # Pokédex opens another Pokédex inside itself) and says the block's [key, line] whenever the key changes, the first
  # line queued after what opened the screen. One that closes over another has that one say its line again.
  class XenoverseCursorScreen
    @showing = []

    # The readers of the screens open now, the one in front last.
    def self.showing; @showing; end

    # param slot the cursor's name
    def initialize(slot, &line)
      @slot, @line, @stack = slot, line, []
    end

    # Starts reading a screen that opens over the one before.
    def watch(scene)
      @stack.push(scene)
      XenoverseCursorScreen.showing.push(self)
      @opening = true
      PokeAccess::Cursor.reset(self, @slot)
    end

    # Forgets the screen in front as it closes, and has the one under it, of this reader or another, read again.
    def unwatch
      @stack.pop
      XenoverseCursorScreen.showing.pop
      PokeAccess::Info.clear_text
      again
      under = XenoverseCursorScreen.showing.last
      under.again if under
    end

    # Says the line in front again though its key has not moved, as a page or a message opened from it closes.
    def again
      PokeAccess::Cursor.reset(self, @slot)
    end

    # The screen in front, or nil.
    def scene
      @stack.last
    end

    # Says the line of the screen in front when its key changes; under a message it waits, as a field may ask two
    # questions in a row.
    def poll
      return if @stack.empty? || PokeAccess.message_depth > 0
      pair = @line.call(@stack.last, @opening)
      return unless pair.is_a?(Array) && !pair[0].nil? && !pair[1].to_s.empty?
      spoken = PokeAccess::Cursor.announce(self, @slot, pair[0], !@opening) do
        PokeAccess::Info.set_info(:text, pair[1])
        pair[1]
      end
      @opening = false if spoken
    end
  end

  # PokéWES (0197) and what it opens: its four apps (@index), the MN gems (MNScene), the achievements
  # (0129, AchievementsScreen) and the Pokédex (0216-0220: DexMain, DexInfo, DexSearch, DexSearchChoice).
  module XenoverseWES
    # The app under PokéWES's cursor, by the label painted for it; the Retrodex key's painted hint after the first.
    def self.app(scene, opening)
      index = PokeAccess.ivar(scene, :@index)
      labels = [:@text, :@text1, :@text2, :@text3].map { |iv| (PokeAccess.ivar(scene, iv)[0][0] rescue nil) }
      return nil unless index.is_a?(Integer) && labels[index]
      line = PokeAccess::Verbosity.list_entry(PokeAccess.clean(labels[index].to_s), index + 1, labels.length)
      retro = PokeAccess::XenoversePainted.of_sprite(PokeAccess.sprite(scene, "rd")).first
      line = PokeAccess::Verbosity.with_hint(line, retro) if opening && retro
      [index, line]
    end

    # The gem under the MN cursor: its painted name and the description painted for it, both hidden until it is won
    # (switches 186-190, as the scene tests them), when a black shape stands in its place.
    def self.gem(scene, _opening)
      index = PokeAccess.ivar(scene, :@index)
      return nil unless index.is_a?(Integer) && index >= 0 && index < 5 && lit?(scene)
      return [index, PokeAccess::Verbosity.list_entry(PokeAccess::I18n.t(:opt_unavailable), index + 1, 5)] unless $game_switches[186 + index]
      names = [:@name, :@name1, :@name2, :@name3, :@name4].map { |iv| (PokeAccess.ivar(scene, iv)[0][0] rescue nil) }
      overlays = [:@overlay, :@overlay1, :@overlay2, :@overlay3, :@overlay4].map { |iv| PokeAccess.ivar(scene, iv) }
      name = PokeAccess::Verbosity.list_entry(PokeAccess.clean(names[index].to_s), index + 1, 5)
      [index, PokeAccess.sentences([name, PokeAccess::XenoversePainted.of(overlays[index]).first].compact)]
    end

    # False once the MN screen goes dark, or goes, for the move of a gem used from it.
    def self.lit?(scene)
      view = PokeAccess.ivar(scene, :@viewport)
      return true unless view
      !view.disposed? && view.color.alpha.to_i == 0
    end

    # The selected achievement as its row paints it: the title or ???, the description, then the progress, which its bar
    # hides behind ??? too until the first step.
    def self.achievement(scene, opening)
      index = PokeAccess.ivar(scene, :@index)
      total = PokeAccess.ivar(scene, :@amount)
      rows = PokeAccess::XenoversePainted.of_sprite(PokeAccess.sprite(scene, "item7"))
      return nil unless index.is_a?(Integer) && total.is_a?(Integer) && !rows.empty?
      progress, words = rows.partition { |r| r =~ /\A\d+\/\d+\z/ }
      words, hidden = words.partition { |r| r != "???" }
      words = hidden.uniq if words.empty?
      parts = [PokeAccess::Verbosity.list_entry(words.shift.to_s, index + 1, total)].concat(words).concat(progress)
      title = opening ? PokeAccess::XenoversePainted.of_sprite(PokeAccess.sprite(scene, "bg")).first : nil
      [[index, rows], PokeAccess.sentences([title].compact + parts)]
    end

    # The Pokémon under the Pokédex cursor: its name, or unknown, with its place in the list, and seen or caught; the
    # first time after the painted description and counts, and the Search and Xenodex keys as a hint.
    def self.dex(scene, opening)
      list = PokeAccess.ivar(scene, :@dexlist)
      index = PokeAccess.ivar(scene, :@selIndex)
      last = PokeAccess.ivar(scene, :@lastpokemonIndex)
      return nil unless list.is_a?(Array) && index.is_a?(Integer) && last.is_a?(Integer) && list[index]
      species = list[index]
      seen = ($Trainer.seen[species] rescue false)
      owned = ($Trainer.owned[species] rescue false)
      name = seen ? PokeAccess::Data.species_name(species).to_s : PokeAccess::I18n.t(:dex_unknown)
      line = PokeAccess::Verbosity.list_entry(name, index + 1, last + 1)
      line = "#{line}, #{PokeAccess::I18n.t(owned ? :dex_caught : :dex_seen)}" if seen
      line = dex_opening(scene, line) if opening
      [[list.object_id, index], line]
    end

    # The painted description and counts before the first line, Search and Xenodex after it as a hint.
    def self.dex_opening(scene, line)
      rows = PokeAccess::XenoversePainted.of_sprite(PokeAccess.sprite(scene, "overlay"))
      return line if rows.length < 4
      counts = PokeAccess::I18n.t(:dex_region_counts, :name => rows[3], :seen => rows[0], :owned => rows[1])
      text = PokeAccess.sentences([counts, line])
      PokeAccess::XenoversePainted.with_hint(text, [[rows[5], :y, "S"], [rows[6], :a, "Z"]])
    end

    # The field or button under the search cursor: a field's painted name and value, a button's label.
    def self.search(scene, _opening)
      index = PokeAccess.ivar(scene, :@fieldIndex)
      return nil unless index.is_a?(Integer)
      if index >= 7
        label = (PokeAccess.ivar(scene, :@buttonTexts)[index - 7] rescue nil)
        return label ? [index, PokeAccess.clean(label.to_s)] : nil
      end
      rows = PokeAccess::XenoversePainted.of_sprite(PokeAccess.sprite(scene, "field#{index}"))
      return nil if rows.empty?
      text = rows.length > 1 ? PokeAccess::I18n.t(:xenoverse_named, :name => rows[0], :text => filter_word(rows[1])) : rows[0]
      [[index, text], text]
    end

    # A search value as said: the dash painted for none by its word, since a screen reader may drop it.
    def self.filter_word(text)
      text == "-" ? PokeAccess::I18n.t(:sum_none) : text
    end

    # Says that the search button Reset left every field without a value, as its last one is painted anew.
    def self.reset(scene, field)
      return unless field == 5 && PokeAccess.ivar(scene, :@fieldIndex) == 8
      PokeAccess.speak(PokeAccess::I18n.t(:xenoverse_dex_reset), true)
    end

    # The option under a search choice's cursor.
    def self.choice(scene, _opening)
      index = PokeAccess.ivar(scene, :@selectionIndex)
      options = PokeAccess.ivar(scene, :@input)
      return nil unless index.is_a?(Integer) && options.is_a?(Array) && options[index]
      option = filter_word(PokeAccess.clean(options[index].to_s))
      [index, PokeAccess::Verbosity.list_entry(option, index + 1, options.length)]
    end
  end
end

PokeAccess::XenoverseWES::READERS = [
  ["PokeWES", :commands, :app], ["MNScene", :initialize, :gem], ["AchievementsScreen", :openScene, :achievement],
  ["DexMain", :inputHandle, :dex], ["DexSearch", :handleInput, :search], ["DexSearchChoice", :selectChoice, :choice]
].inject({}) do |readers, (cls, meth, line)|
  readers[line] = PokeAccess::XenoverseCursorScreen.new("xenoverse_wes_#{line}".to_sym) do |scene, opening|
    PokeAccess::XenoverseWES.send(line, scene, opening)
  end
  PokeAccess::SceneWatcher.wire(cls, meth, readers[line])
  readers
end
PokeAccess::Game.define("xenoverse") do
  readers = PokeAccess::XenoverseWES::READERS
  after("DexSearch", :updateField) { |scene, _r, args| PokeAccess::XenoverseWES.reset(scene, args[0]) }
  after("DexMain", :showMainDex, :hook_container => true) { |_scene, _r, _a| readers[:dex].again }
  kernel("pbShowMap", :after) { |_args, _r| readers[:app].again }
  # The gems say why a move cannot be used, and the search that it found none, in a message over the cursor.
  kernel("pbDisposeMessageWindow", :after) { |_args, _r| [:gem, :search].each { |line| readers[line].again } }
end
