# Menu screens' own prompts and results (party, bag, storage, mart, save, relearner, summary, facility shops), drawn
# on their help window outside pbMessageDisplay, read through say_screen_message; battle scenes have their own.
module PokeAccess
  # The player-facing menu scene classes, in both gen-6 and modern naming (the hook guards on existence).
  SCREEN_MSG_SCENES = [
    "PokemonScreen_Scene", "PokemonParty_Scene", "PokemonBag_Scene", "PokemonStorageScene",
    "ItemStorageScene", "ItemStorage_Scene", "TossItemScene", "WithdrawItemScene",
    "PokemonSaveScene", "PokemonSave_Scene", "MoveRelearnerScene", "MoveRelearner_Scene",
    "PokemonMartScene", "PokemonMart_Scene", "BattlePointShop_Scene", "BattleSwapScene",
    "PurifyChamberScene", "RelicStoneScene", "PokemonSummary_Scene", "PokemonSummaryScene"
  ]
  # The message-drawing methods these scenes use; pbShowCommands carries a yes/no's question (read before, as it
  # blocks), and in two scenes a command list first, which say_screen_message skips by reading only a String.
  SCREEN_MSG_METHODS = [:pbDisplay, :pbDisplayPaused, :pbConfirm, :pbDisplayConfirm, :pbShowCommands]
end

# Deliberate over-binding (each scene has only some of these methods), hence :optional: absences are not typos.
PokeAccess::SCREEN_MSG_SCENES.each do |cname|
  PokeAccess::SCREEN_MSG_METHODS.each do |meth|
    PokeAccess::Hooks.before_hook(cname, meth, :optional => true) do |_scene, args|
      PokeAccess.say_screen_message(args)
    end
  end
end

# The party's menu of actions and its yes or no open on the member chosen: T goes on with that Pokemon while Ctrl+T says
# the question and the option focused (Info.asked_over).
["PokemonScreen_Scene", "PokemonParty_Scene"].each do |cname|
  [:pbShowCommands, :pbDisplayConfirm].each do |meth|
    PokeAccess::Hooks.around_hook(cname, meth, :optional => true) do |_scene, nxt, args|
      next nxt.call unless args[0].is_a?(String)
      PokeAccess::Info.asked_over(PokeAccess.clean(args[0])) { nxt.call }
    end
  end
end

# The PC's command window opens over the box. While it is up, read its question and the focused answer.
PokeAccess::Hooks.around_hook("PokemonStorageScene", :pbShowCommands, :optional => true) do |_scene, nxt, args|
  next nxt.call unless args[0].is_a?(String) && args[1].is_a?(Array)
  PokeAccess::Info.while_shown(PokeAccess.clean(args[0])) { nxt.call }
end

# The item-storage title (Withdraw or Toss), captured on open as the first caption painted (the modern era paints
# the list first), queued. The Withdraw/Toss subclasses override only initialize, so the parent covers them.
PokeAccess::Hooks.variants(["ItemStorageScene", "ItemStorage_Scene"], :pbStartScene) do |cname|
  PokeAccess::Hooks.around_hook(cname, :pbStartScene, :optional => true) do |_s, nxt, _a|
    PokeAccess::PaintCapture.arm(:itemstorage_title)
    begin
      nxt.call
    ensure
      rows = PokeAccess::PaintCapture.take(:itemstorage_title, :dtex)
      t = PokeAccess.clean(rows.is_a?(Array) ? rows.first.to_s : "")
      PokeAccess.speak(t, false)
    end
  end
end

# The party screen's help line ("Move to where?"): said on change, queued, after the setter runs, since a screen
# hiding the line moves its window away there.
module PokeAccess
  # Says a party screen's help line when it changed, unless its help window is hidden; a line moved off screen is
  # kept for the destination mode it may name (say_mode_help).
  def self.say_party_help(scene, text)
    win = PokeAccess.sprite(scene, "helpwindow")
    return if win && !(win.visible rescue true)
    t = PokeAccess.clean(text.to_s)
    return if t.empty? || !PokeAccess::Cursor.changed?(scene, :party_help, t)
    if win && (win.y rescue 0).to_i >= Graphics.height
      scene.instance_variable_set(:@access_party_help, t)
    else
      PokeAccess.speak(t, false)
    end
  end

  # As a choice opens: a destination mode (Switch, Softboiled, an item's Move) says the help line its screen moved
  # off screen, queued, since only the panels' tint shows the mode; a plain choice drops that line unsaid.
  def self.say_mode_help(scene, switching)
    t = PokeAccess.ivar(scene, :@access_party_help)
    scene.instance_variable_set(:@access_party_help, nil)
    PokeAccess.speak(t, false) if switching && t
  end
end

["PokemonScreen_Scene", "PokemonParty_Scene"].each do |cname|
  PokeAccess::Hooks.around_hook(cname, :pbSetHelpText, :optional => true) do |scene, nxt, args|
    r = nxt.call
    PokeAccess.say_party_help(scene, args[0])
    r
  end
end

# The pause menu's info box (pbShowInfo: Safari steps and balls, the contest's catch), queued before the focused
# command; PokemonMenu_Scene on gen-6, PokemonPauseMenu_Scene from v19.
module PokeAccess
  # Says an info box's text, queued: a line of the box per piece, a line ending in a colon (a heading) joined to the
  # line under it. Answers whether anything was said.
  def self.say_info_box(text)
    return false unless text.is_a?(String)
    parts = []
    text.split(/\n/).map { |l| PokeAccess.clean(l) }.reject { |l| l.empty? }.each do |l|
      if parts.last.to_s =~ /:\z/
        parts[-1] = "#{parts[-1]} #{l}"
      else
        parts.push(l)
      end
    end
    return false if parts.empty?
    PokeAccess.speak(parts.join(", "), false)
    true
  end
end

["PokemonMenu_Scene", "PokemonPauseMenu_Scene"].each do |cname|
  PokeAccess::Hooks.before_hook(cname, :pbShowInfo, :optional => true) do |_scene, args|
    PokeAccess.say_info_box(args[0])
  end
end
