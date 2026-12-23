# v22 pause menu (UI::PauseMenuVisuals): its command window, possibly inactive, is claimed with the mod's own flag
# (never @ignore_input, the engine's) and read here per frame by index; @commands is [[ids], [names]]. The menu sets its
# commands on opening and on the way back from each screen or refused question: the info key reads the trainer again,
# and the option left under the cursor is said again, queued.
if PokeAccess::Engine.has?("UI::PauseMenuVisuals")
  PokeAccess::Hooks.after_hook("UI::PauseMenuVisuals", :set_commands) do |vis, _ret, _args|
    PokeAccess.dedicate((vis.instance_variable_get(:@sprites)[:commands] rescue nil))
    PokeAccess::Info.set_info(:trainer, nil)
    vis.instance_variable_set(:@access_pause_idx, :back) if PokeAccess.ivar(vis, :@access_pause_idx)
  end

  # The info box (show_info: Safari steps and balls, the contest's catch), queued as the older pause menus' is; the
  # next command read queues behind it instead of cutting it.
  PokeAccess::Hooks.before_hook("UI::PauseMenuVisuals", :show_info, :optional => true) do |vis, args|
    vis.instance_variable_set(:@access_pause_info, true) if PokeAccess.say_info_box(args[0])
  end

  PokeAccess::Hooks.after_hook("UI::PauseMenuVisuals", :update_visuals) do |vis, _ret, _args|
    cmds = PokeAccess.ivar(vis, :@commands)
    win  = (vis.instance_variable_get(:@sprites)[:commands] rescue nil)
    next unless win && cmds && cmds[1]
    behind_info = PokeAccess.ivar(vis, :@access_pause_info)
    vis.instance_variable_set(:@access_pause_info, nil) if behind_info
    idx = (win.index rescue nil)
    next unless idx && idx >= 0
    said = PokeAccess.ivar(vis, :@access_pause_idx)
    next if idx == said
    vis.instance_variable_set(:@access_pause_idx, idx)
    name = cmds[1][idx]
    PokeAccess.speak(name.to_s, !behind_info && said != :back)
  end
end
