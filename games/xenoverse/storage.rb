module PokeAccess
  # The PC (0226_NewStorage, NewPokemonStorage, which pbPokeCenterPC opens from 78 PC events): a 4x4 box beside the
  # party's six slots under one cursor (@selIndex, 0-15 the box, 16-21 the party), a held Pokemon (@heldmon), and menus
  # of its own over it: the five actions (@s, @index), a command list (@c, @cmdid), the box to jump to (@s["qtbg"]) and
  # the marks (@m, whose cursor picture stands over the mark it toggles).
  module XenoverseStorage
    MARK_X = 348
    MARK_STEP = 22

    # Starts reading a PC that opens.
    def self.watch(scene)
      @scene, @mode, @box, @commands, @ask, @marked = scene, nil, nil, nil, nil, nil
      PokeAccess::Cursor.reset(self, :xenoverse_storage)
    end

    # Forgets the PC as it closes.
    def self.unwatch
      PokeAccess::Info.clear_text
      PokeAccess::XenoversePainted.forget
      @scene = nil
    end

    # Keeps what a command list or a number box asks, and the Pokemon whose marks are set, while each runs.
    def self.asking(kind, args)
      @commands = kind == :commands ? [args[0].to_s, args[1]] : @commands
      @ask = kind == :number ? args[0].to_s : @ask
      @marked = kind == :marks ? args[0] : @marked
    end

    # Says what the cursor of the menu in front stands on whenever it changes, once no message is shown over the PC.
    def self.poll
      scene = @scene
      return if scene.nil? || PokeAccess.message_depth > 0
      mode, key, text = focus(scene)
      return if mode.nil? || key.nil?
      option = text
      box = (PokeAccess.ivar(scene, :@storage).currentBox rescue nil)
      if mode != @mode
        text = PokeAccess.sentences([heading(scene, mode), text])
      elsif box != @box
        text = PokeAccess.sentences([box_name(scene), text])
      end
      first = @mode.nil?
      @mode, @box = mode, box
      PokeAccess::Cursor.announce(self, :xenoverse_storage, [mode, key], !first) do
        publish(scene, mode, option, text)
        text
      end
    end

    # Puts the menu in front on the info keys: a command list has its question there (Info.asked_over) and adds the
    # option; the actions and the marks leave T on their Pokemon; a number goes with its question; the rest is the line
    # said.
    def self.publish(scene, mode, option, line)
      return PokeAccess::Info.option(option) if mode == :commands
      return PokeAccess::Info.set_info(:text, line) if mode == :grid
      whole = PokeAccess.sentences([heading(scene, mode), option])
      over = mode == :number ? "" : heading(scene, :actions)
      PokeAccess::Info.set_info(:text, over.empty? ? whole : over, whole)
    end

    # The menu in front, the key of its cursor and the line it says.
    def self.focus(scene)
      marks = live(PokeAccess.ivar(scene, :@m), "cursor")
      return [:marks].concat(marks_focus(marks)) if marks
      commands = live(PokeAccess.ivar(scene, :@c), "box")
      return [:commands].concat(commands_focus(scene)) if commands && @commands
      menu = PokeAccess.ivar(scene, :@s)
      number = live(menu, "qtbg")
      if number
        n = PokeAccess::XenoversePainted.of_sprite(number).last.to_i
        return [:number, n, n.to_s]
      end
      return [:actions].concat(actions_focus(scene)) if live(menu, "sac0")
      [:grid].concat(grid_focus(scene))
    end

    # The sprite under key of a menu's hash while it is shown, or nil.
    def self.live(hash, key)
      sprite = hash.is_a?(Hash) ? hash[key] : nil
      return nil if sprite.nil? || (sprite.disposed? rescue true)
      sprite
    end

    # What leads a menu's first line: the box's painted name and the bar's keys, the question, or the Pokemon.
    def self.heading(scene, mode)
      line = case mode
             when :grid then grid_heading(scene)
             when :commands then @commands[0]
             when :number then @ask
             when :actions then actions_heading(scene)
             when :marks then PokeAccess::XenoversePainted.of_sprite(PokeAccess.ivar(scene, :@m)["box"]).last
             end
      PokeAccess.clean(line.to_s)
    end

    # The name painted over the box.
    def self.box_name(scene)
      PokeAccess::XenoversePainted.of_sprite(PokeAccess.sprite(scene, "boxname")).last.to_s
    end

    # True while the box on show is the one the storage is on: as L and R slide the next one in, the grid still holds
    # the box that leaves.
    def self.settled?(scene, box)
      shown = (PokeAccess.sprite(scene, "box").currentbox rescue nil)
      kept = (PokeAccess.ivar(scene, :@storage)[box] rescue nil)
      shown.nil? || kept.nil? || shown.equal?(kept)
    end

    # Says the slot, or the action, again as a screen opened over the PC closes.
    def self.again
      PokeAccess::Cursor.reset(self, :xenoverse_storage) if @scene
    end

    # The box's painted name, with the lower bar's Jump and Actions after it while key hints are said.
    def self.grid_heading(scene)
      name = box_name(scene)
      bar = PokeAccess::XenoversePainted.of_sprite(PokeAccess.sprite(scene, "lbo"))
      PokeAccess::XenoversePainted.with_hint(name, [[bar[0], :x, "A"], [bar[1], :y, "S"]])
    end

    # The grid's slot: the Pokemon there or empty, what the held one does there, and the slot's place.
    def self.grid_focus(scene)
      index = PokeAccess.ivar(scene, :@selIndex)
      return [nil, nil] unless index.is_a?(Integer)
      pk = slot_pokemon(scene, index)
      held = PokeAccess.ivar(scene, :@heldmon)
      box = (PokeAccess.ivar(scene, :@storage).currentBox rescue nil)
      return [nil, nil] unless settled?(scene, box)
      [[box, index, pk.object_id, held.object_id], slot_line(slot_text(pk, held), index)]
    end

    # The Pokemon in a grid slot, or nil.
    def self.slot_pokemon(scene, index)
      if index <= 15
        (PokeAccess.sprite(scene, "box").currentbox[index] rescue nil)
      else
        (PokeAccess.sprite(scene, "partybox").party[index - 16] rescue nil)
      end
    end

    # A slot's Pokemon by name and level with the shiny star and the item icon its box icon carries, or empty, as the
    # held Pokemon would meet it.
    def self.slot_text(pk, held)
      return PokeAccess::I18n.t(:xenoverse_holding, :name => held.name) if held && held.equal?(pk)
      line = pk ? stored_line(pk) : nil
      return line || PokeAccess::I18n.t(:pc_empty) unless held
      line ? PokeAccess::I18n.t(:pc_swap, :name => line, :held => held.name) : PokeAccess::I18n.t(:pc_place, :held => held.name)
    end

    # A stored Pokemon as its icon shows it: name and level (an egg as an egg), then the shiny star and that it holds an
    # item.
    def self.stored_line(pk)
      return PokeAccess::Party.egg_word(pk) if PokeAccess::Summary.egg?(pk)
      parts = [[PokeAccess::I18n.t(:pc_slot, :name => pk.name, :level => pk.level), :brief]]
      parts.push([PokeAccess::Party.shiny_word(pk), :full]) if PokeAccess::Party.shiny?(pk)
      parts.push([PokeAccess::Party.held_icon(pk), :full])
      PokeAccess::Verbosity.line(:pc_slot, parts)
    end

    # A slot's line with its place: its row and column in the box, or its number in the party.
    def self.slot_line(slot, index)
      return slot + PokeAccess::I18n.t(:pc_pos, :row => index / 4 + 1, :col => index % 4 + 1) if index <= 15
      entry = PokeAccess::Verbosity.list_entry(PokeAccess::I18n.t(:pc_team), index - 15, 6)
      PokeAccess::I18n.t(:xenoverse_pc_party, :slot => slot, :entry => entry)
    end

    # The actions bar's painted Pokemon: its name and level, and the marks set on it.
    def self.actions_heading(scene)
      bar = PokeAccess::XenoversePainted.of_sprite(PokeAccess.ivar(scene, :@s)["bar"])
      line = bar.length < 2 ? bar[0].to_s : PokeAccess::I18n.t(:xenoverse_pc_bar, :name => bar[0], :level => bar[1])
      marks = PokeAccess::Marking.shown(slot_pokemon(scene, PokeAccess.ivar(scene, :@selIndex).to_i))
      marks.empty? ? line : PokeAccess.sentences([line, PokeAccess::I18n.t(:mk_list, :list => marks.join(", "))])
    end

    # The action under the cursor, by the label painted on its button.
    def self.actions_focus(scene)
      index = PokeAccess.ivar(scene, :@index)
      buttons = PokeAccess.ivar(scene, :@acsel)
      return [nil, nil] unless index.is_a?(Integer) && buttons.is_a?(Array) && buttons[index]
      label = PokeAccess::XenoversePainted.of(buttons[index]).last.to_s
      [index, PokeAccess::Verbosity.list_entry(label, index + 1, buttons.length)]
    end

    # The command under the cursor of the list the scene asked for.
    def self.commands_focus(scene)
      index = PokeAccess.ivar(scene, :@cmdid)
      list = @commands[1]
      return [nil, nil] unless index.is_a?(Integer) && list.is_a?(Array) && list[index]
      [index, PokeAccess::Verbosity.list_entry(PokeAccess.clean(list[index].to_s), index + 1, list.length)]
    end

    # The mark under the marks cursor, settled on one, and whether the Pokemon has it.
    def self.marks_focus(cursor)
      x = (cursor.x rescue nil)
      return [nil, nil] unless x.is_a?(Numeric) && (x.to_i - MARK_X) % MARK_STEP == 0
      id = (x.to_i - MARK_X) / MARK_STEP
      name = PokeAccess::Marking::NAMES[id]
      marks = (@marked.markings rescue 0).to_i
      return [nil, nil] unless name
      state = (marks >> id) & 1 == 1 ? :mk_on : :mk_off
      line = PokeAccess::I18n.t(:xenoverse_mark, :name => PokeAccess::I18n.t(name), :state => PokeAccess::I18n.t(state))
      [[id, marks], line]
    end
  end
end

PokeAccess::SceneWatcher.wire("NewPokemonStorage", :initialize, PokeAccess::XenoverseStorage)
PokeAccess::Game.define("xenoverse") do
  [[:showCommands, :commands], [:chooseNumber, :number], [:setMarkings, :marks]].each do |meth, kind|
    before("NewPokemonStorage", meth) { |_scene, args| PokeAccess::XenoverseStorage.asking(kind, args) }
  end
  around("NewPokemonStorage", :showCommands) do |_scene, nxt, args|
    PokeAccess::Info.asked_over(PokeAccess.clean(args[0].to_s)) { nxt.call }
  end
  after("PokemonSummary", :pbStartScreen, :hook_container => true) { |_s, _r, _a| PokeAccess::XenoverseStorage.again }
  after("NewPokemonStorage", :giveItem, :hook_container => true) { |_s, _r, _a| PokeAccess::XenoverseStorage.again }
end
