module PokeAccess
  # Pokegear phone contacts: "ready for rematch" after a contact whose icon says so, read off the live phone scene; the
  # "no signal" icon, and the contact being moved, whose name turns red.
  module Phone
    @scene = nil

    # Holds / releases the active phone scene around its run.
    def self.watch(s); @scene = s; end
    def self.unwatch; @scene = nil; end

    # True if the contact at list index i is ready for a rematch (dual-engine).
    def self.rematch_ready?(i)
      sc = @scene
      return false unless sc
      cts = PokeAccess.ivar(sc, :@contacts)
      return (cts[i].can_rematch? rescue false) if cts && cts[i]
      trs = PokeAccess.ivar(sc, :@trainers)
      t = (trs ? trs[i] : nil)
      (t.is_a?(Array) && t.length > 3) ? !!t[3] : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # Says the crossed-out signal icon as the phone opens; the plain one says nothing.
    def self.say_signal(scene)
      icon = (PokeAccess.sprite(scene, "signal").name rescue nil)
      PokeAccess.speak(PokeAccess::I18n.t(:phone_no_signal), false) if icon.to_s =~ /nosignal/i
    end

    # Notes the contact picked up to be moved, or none once it is put down, and has its row said again.
    def self.moving(win, on)
      cmds = PokeAccess.ivar(win, :@commands)
      win.instance_variable_set(:@access_moving, on && cmds.is_a?(Array) ? cmds[win.index].to_s : nil)
      PokeAccess::Cursor.reset(win, :cmd_focus)
    end

    # Says the contact being moved once the list is written again with it in its new place.
    def self.moved(scene)
      win = PokeAccess.sprite(scene, "list")
      return unless PokeAccess.ivar(win, :@access_moving)
      PokeAccess.speak(row(win, win.index), true, :menu)
      PokeAccess::Menus.mark_read(win)
    end

    # A contact's row; while one is being moved, that one with its place, and nothing until the list is written again.
    def self.row(win, i)
      cmds = PokeAccess.ivar(win, :@commands)
      name = (cmds && cmds[i]) ? cmds[i].to_s : ""
      name = "#{name}, #{PokeAccess::I18n.t(:phone_rematch)}" if rematch_ready?(i)
      held = PokeAccess.ivar(win, :@access_moving)
      return name unless held
      return "" unless cmds && cmds[i].to_s == held
      [name, PokeAccess::I18n.t(:bag_moving), PokeAccess::I18n.t(:list_pos, :i => i + 1, :n => cmds.length)].join(", ")
    end
  end
end

# Holds the live phone scene: modern between pbStartScene and pbEndScene, gen-6 around its single start.
PokeAccess::Hooks.after_hook("PokemonPhone_Scene", :pbStartScene) do |scene, _r, _a|
  PokeAccess::Phone.watch(scene)
  PokeAccess::Phone.say_signal(scene)
end
PokeAccess::Hooks.after_hook("PokemonPhone_Scene", :pbEndScene) { |_s, _r, _a| PokeAccess::Phone.unwatch }
PokeAccess::Hooks.around_hook("PokemonPhoneScene", :start) do |scene, call_next, _a|
  PokeAccess::Phone.watch(scene)
  begin
    call_next.call
  ensure
    PokeAccess::Phone.unwatch
  end
end

# Contact list (Window_PhoneList): Phone.row, and Action's moving of a contact.
PokeAccess::Menus.def_extractor("Window_PhoneList") { |win, i| PokeAccess::Phone.row(win, i) }
PokeAccess::Hooks.after_hook("Window_PhoneList", :switching=, :optional => true) do |win, _r, args|
  PokeAccess::Phone.moving(win, args[0])
end
PokeAccess::Hooks.after_hook("PokemonPhone_Scene", :pbRefreshList, :optional => true) do |scene, _r, _a|
  PokeAccess::Phone.moved(scene)
end
