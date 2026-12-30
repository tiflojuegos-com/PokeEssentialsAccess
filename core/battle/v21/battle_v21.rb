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
# - the battle, kept off each message so the hp key can read the active battlers;
# - whose orders the command menu asks for, kept until the menu is written, and who chooses a target;
# - the ability splash, said before the original, which is the blocking animation and runs only with the splash on;
# - level-up stat gains (v18+ argument order), said before the original blocks on its panels, the gains' own muted and
#   the totals' after it read as it shows.
["Battle::Scene", "Battle::Visuals"].each do |cname|
  PokeAccess::Hooks.before_hook(cname, :pbDisplayMessage) do |scene, _args|
    PokeAccess::Battle.set_battle(scene.instance_variable_get(:@battle))
  end
  PokeAccess::Hooks.before_hook(cname, :pbCommandMenuEx, :optional => true) do |scene, args|
    PokeAccess::Battle.commanding(scene, args[0])
  end
  PokeAccess::Hooks.around_hook(cname, :pbChooseTarget, :optional => true) do |scene, nxt, args|
    PokeAccess::BattleScene.choosing_target(scene, args[0]) { nxt.call }
  end
  PokeAccess::Hooks.before_hook(cname, :pbShowAbilitySplash) do |_s, args|
    PokeAccess.speak(PokeAccess::BattleScene.ability_text(args[0]), false)
  end
  PokeAccess::Hooks.around_hook(cname, :pbLevelUp) do |_s, nxt, a|
    PokeAccess::ModalPanel.level_up(a, true) { nxt.call }
  end
end
PokeAccess::ModalPanel.watch_scene("Battle::Scene")

# The battle's messages, said as the scene's method that shows each one starts: the plain one and pbDisplay, its alias,
# which keeps the unhooked method (what an item used in battle says it did); the paused one (exp, level up); and the
# question of a prompt with options, whose method is the modal loop. Each is on the info keys meanwhile, and a message
# until the next one as a turn plays out (TurnLines). A scene may write them itself or, as La Base de Sky's does, through
# pbMessageDisplay (say_shown). v22's always do, and the dialogue reader says them there.
[:pbDisplayMessage, :pbDisplay, :pbDisplayPausedMessage].each do |meth|
  PokeAccess::Hooks.around_hook("Battle::Scene", meth, :optional => meth != :pbDisplayMessage) do |_scene, nxt, args|
    PokeAccess.say_shown(args[0]) { PokeAccess::TurnLines.showing(PokeAccess.dialogue_text(args[0])) { nxt.call } }
  end
end
PokeAccess::Hooks.around_hook("Battle::Scene", :pbShowCommands, :optional => true) do |_scene, nxt, args|
  PokeAccess.say_shown(args[0]) { PokeAccess::Info.while_shown(PokeAccess.dialogue_text(args[0])) { nxt.call } }
end
PokeAccess::Hooks.before_hook("Battle::Visuals", :pbDisplayMessage, :optional => true) do |_visuals, args|
  PokeAccess::TurnLines.take(PokeAccess.dialogue_text(args[0]))
end

# Whose orders the command menu asks for, as its box is given the question.
PokeAccess::Hooks.after_hook("Battle::Scene::CommandMenu", :setTexts, :optional => true) do |_menu, _r, args|
  PokeAccess::Battle.say_commanded(args[0].is_a?(Array) ? args[0][0] : nil)
end

# Damage and healing off the battler's pbReduceHP and pbRecoverHP (the scene's pbHPChanged needs an animation). The
# loss wraps the call and the gain is a container, as a plugin's messages inside are read too; a loss leaving hp no
# lower is not said.
PokeAccess::Hooks.around_hook("Battle::Battler", :pbReduceHP) do |battler, nxt, _a|
  before = (battler.hp rescue nil)
  ret = nxt.call
  PokeAccess::Battle.announce_hp_change(battler, battler.hp + ret.to_i) unless before && battler.hp >= before
  ret
end
PokeAccess::Hooks.after_hook("Battle::Battler", :pbRecoverHP, :hook_container => true) do |battler, ret, _a|
  PokeAccess::Battle.announce_hp_change(battler, battler.hp - ret.to_i)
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
  PokeAccess::BattleScene.shift_mode(menu, args[0])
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
