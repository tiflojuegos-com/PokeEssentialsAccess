# Battle::Scene hooks for v19-v21.1 and the Sky fork: menu navigation and opening, messages, hp changes, ability
# splash, mechanic toggles and level-up. Menu navigation, messages, the ability splash, level-up and the databox bind
# under Battle::Visuals too, v22's name for the scene; pbDisplayPausedMessage, pbShowCommands and pbFightMenu do not,
# though v22 has them: it says their text through pbMessageDisplay, and its pbFightMenu names no mechanic. Each name
# binds only where the game defines it, both written out for the static censuses. The spoken content lives in
# PokeAccess::BattleScene, shared with v22.

# Battle menu navigation (command, fight, target) on index=.
PokeAccess::Hooks.after_hook("Battle::Scene::MenuBase", :index=) do |menu, _r, _a|
  PokeAccess::BattleScene.index_set(menu)
end
PokeAccess::Hooks.after_hook("Battle::Visuals::MenuBase", :index=) do |menu, _r, _a|
  PokeAccess::BattleScene.index_set(menu)
end

# Battle menu opening (setIndexAndMode, bypassing mode=): the first option, queued; @access_mega is primed with the
# opening mode, and a button that opens available is said after the move.
if PokeAccess::Engine.has?("Battle::Scene::MenuBase#setIndexAndMode")
  PokeAccess::Hooks.after_hook("Battle::Scene::MenuBase", :setIndexAndMode) do |menu, _r, args|
    fight = PokeAccess::BattleScene.scene_kind?(menu, "FightMenu")
    m = args[1]
    menu.instance_variable_set(:@access_mega, m) if fight && m.is_a?(Integer)
    PokeAccess::BattleScene.read_menu(menu, false)
    PokeAccess.speak(PokeAccess::Battle.ready_text(PokeAccess::Battle.special_action), false) if fight && m == 1
  end
end

# Under each scene name:
# - battle messages, also capturing the battle so the hp key can read the active battlers; on v22 only the battle is
#   kept, as the scene hands the text to pbMessageDisplay, which the dialogue reader says (BattleScene.message_shown?);
# - the ability splash, said before the original, which is the blocking animation and runs only with the splash on;
# - level-up stat gains (v18+ argument order), said before the original blocks on its panels, which are muted. Two
#   hooks on purpose: an around body's errors propagate, a before-hook's are swallowed.
["Battle::Scene", "Battle::Visuals"].each do |cname|
  PokeAccess::Hooks.before_hook(cname, :pbDisplayMessage) do |scene, args|
    PokeAccess::Battle.set_battle(scene.instance_variable_get(:@battle))
    PokeAccess.say_dialogue(args[0]) if PokeAccess::BattleScene.message_shown?(scene, args)
  end
  PokeAccess::Hooks.before_hook(cname, :pbShowAbilitySplash) do |_s, args|
    PokeAccess.speak(PokeAccess::BattleScene.ability_text(args[0]), false)
  end
  PokeAccess::Hooks.before_hook(cname, :pbLevelUp) do |_s, a|
    PokeAccess.speak(PokeAccess::Battle.levelup_from_args(a, true), false)
  end
  PokeAccess::Hooks.around_hook(cname, :pbLevelUp) do |_s, nxt, _a|
    PokeAccess::ModalPanel.muted { nxt.call }
  end
end

# Paused battle messages (exp, level up); v22's go through pbMessageDisplay, which the dialogue reader says.
PokeAccess::Hooks.before_hook("Battle::Scene", :pbDisplayPausedMessage) do |scene, args|
  PokeAccess.say_dialogue(args[0]) if PokeAccess::BattleScene.message_shown?(scene, args)
end

# The question of a battle prompt with options, which pbShowCommands writes straight onto the message window;
# before, as the original is the modal loop. v22 asks it through pbMessageDisplay.
PokeAccess::Hooks.before_hook("Battle::Scene", :pbShowCommands, :optional => true) do |_s, args|
  PokeAccess.say_dialogue(args[0])
end

# Damage and healing off the battler's pbReduceHP and pbRecoverHP (the scene's pbHPChanged needs an animation). The
# loss wraps the call, as an after hook would mute a plugin's messages inside; one leaving hp no lower is not said.
PokeAccess::Hooks.around_hook("Battle::Battler", :pbReduceHP) do |battler, nxt, _a|
  before = (battler.hp rescue nil)
  ret = nxt.call
  unless before && (battler.hp rescue before) >= before
    PokeAccess.speak(PokeAccess::BattleScene.hp_change_text(battler, ret, true), false)
  end
  ret
end
PokeAccess::Hooks.after_hook("Battle::Battler", :pbRecoverHP) do |battler, ret, _a|
  PokeAccess.speak(PokeAccess::BattleScene.hp_change_text(battler, ret, false), false)
end

# Remembers which mechanic the fight menu opens for, the second argument the Deluxe Battle Kit passes; v22's takes a
# Hash of special actions, which names none.
PokeAccess::Hooks.before_hook("Battle::Scene", :pbFightMenu, :optional => true) do |_s, args|
  PokeAccess::Battle.note_special_action(args[1])
end

# The fight menu's special-action toggle on mode= (:optional, v22 uses mega_evolution_state=), then the renamed
# focused move again, queued. Skipped where the Deluxe Battle Kit's pbToggleSpecialActions names the mechanic.
unless PokeAccess::Engine.has?("Battle#pbToggleSpecialActions")
  PokeAccess::Hooks.after_hook("Battle::Scene::MenuBase", :mode=, :optional => true) do |menu, _r, args|
    PokeAccess::BattleScene.mechanic_mode(menu, args[0])
  end
end

# The shift button coming up available (0 to 1); :optional, absent where the engine has no shift (v22 makes it a
# command of the command menu).
PokeAccess::Hooks.after_hook("Battle::Scene::FightMenu", :shiftMode=, :optional => true) do |menu, _r, args|
  v = args[0]
  PokeAccess.speak(PokeAccess::I18n.t(:bt_shift), false) if v == 1 && menu.instance_variable_get(:@access_shift) != 1
  menu.instance_variable_set(:@access_shift, v)
end

# The icons a databox draws beside a battler's name (icon_own, shiny, icon_mega, icon_primal), as marks.
["Battle::Scene::PokemonDataBox", "Battle::Visuals::PokemonDataBox"].each do |cname|
  PokeAccess::Hooks.around_hook(cname, :refresh, :optional => true) do |box, nxt, _a|
    PokeAccess::Battle.marks_around(box) { nxt.call }
  end
end

# The party lineups, an animation at a trainer battle's start and as a single battler is replaced, under both names.
PokeAccess::Hooks.after_hook("Battle::Scene::Animation::LineupAppear", :initialize, :optional => true) do |anim, _r, _a|
  PokeAccess::BattleLineup.animation_started(anim)
end
PokeAccess::Hooks.after_hook("Battle::Visuals::Animation::LineupAppear", :initialize, :optional => true) do |anim, _r, _a|
  PokeAccess::BattleLineup.animation_started(anim)
end
