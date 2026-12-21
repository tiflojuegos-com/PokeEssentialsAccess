module PokeAccess
  # Deluxe Battle Kit mechanic toggle: after Battle#pbToggleSpecialActions(idxBattler, cmd), says whether the
  # mechanic (mega, dynamax, tera, Z-move...) turned on or off, a Tera with the type its button paints, and the focused
  # move again where the mechanic renamed the moves; the hook is optional, as only the kit has it.
  module DBKBattle
    MECH = { :mega => :dbk_mega, :dynamax => :dbk_dynamax, :tera => :dbk_tera,
             :zmove => :dbk_zmove, :ultra => :dbk_ultra, :style => :dbk_style }
    # Mechanics whose registering swaps the battler's moves for others (Max Moves, Z-Moves) before the toggle.
    RENAMING = [:dynamax, :zmove]

    # The spoken line for toggling a mechanic on/off for a battler, or nil.
    def self.toggle_text(battle, idx, cmd)
      return nil unless cmd
      name = MECH[cmd] ? PokeAccess::I18n.t(MECH[cmd]) : cmd.to_s
      on = (battle.pbBattleMechanicIsRegistered?(idx, cmd) rescue nil)
      return name if on.nil?
      line = PokeAccess::I18n.t(on ? :dbk_on : :dbk_off, :m => name)
      on && cmd == :tera ? with_tera_type(battle, idx, line) : line
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The line of a registered Tera with the type whose icon its button paints.
    def self.with_tera_type(battle, idx, line)
      type = (battle.battlers[idx].tera_type rescue nil)
      name = type && PokeAccess::Data.type_name(type)
      name ? "#{line}, #{name}" : line
    end

    # The fight menu's focused move again, queued, after a toggle that renamed the moves.
    def self.reread_moves(battle, cmd)
      return unless RENAMING.include?(cmd)
      menu = PokeAccess.sprite((battle.scene rescue nil), "fightWindow")
      PokeAccess::BattleScene.read_menu(menu, false) if menu
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Hooks.after_hook("Battle", :pbToggleSpecialActions, :optional => true) do |battle, _ret, args|
  t = PokeAccess::DBKBattle.toggle_text(battle, args[0], args[1])
  PokeAccess.speak(t, true)
  PokeAccess::DBKBattle.reread_moves(battle, args[1])
end

# A styled databox draws the player's side with the Pokemon's own sex sign (not Illusion's) and level, a foe with
# its name alone; the hp and info keys say the same.
PokeAccess::Hooks.override(PokeAccess::Battle, :shown_sex, :tag => "dbk_battle") do |_mod, original, args|
  b = args[0]
  if PokeAccess::Battle.styled_box(b)
    s = (b.index.even? rescue false) ? PokeAccess::Party.sign((b.gender rescue nil)) : nil
    s ? " #{s}" : ""
  else
    original.call
  end
end
PokeAccess::Hooks.override(PokeAccess::Battle, :shown_level, :tag => "dbk_battle") do |_mod, original, args|
  b = args[0]
  PokeAccess::Battle.styled_box(b) && !(b.index.even? rescue false) ? nil : original.call
end

# The icon the kit's databox draws beside a Shadow Pokemon in Hyper Mode.
PokeAccess::Battle.icon_mark(/\Aicon_hyper_mode\z/i, :dbk_mark_hyper)

# The kit's evolution in battle (PokemonEvolutionScene#pbBattleEvolution) writes its "X is evolving!" straight into
# the box, as the evolution scene does, so the box is read while it runs.
PokeAccess::Hooks.around_hook("PokemonEvolutionScene", :pbBattleEvolution, :optional => true) do |scene, nxt, _a|
  PokeAccess::EvolutionText.open(scene)
  begin
    nxt.call
  ensure
    PokeAccess::EvolutionText.close
  end
end

# Midbattle Scripting's speaker: a scripted battle line shows who says it in a name window over the message, so while
# that window shows (a game may hide it), its name leads the next line said, as a message box's name does.
PokeAccess::Hooks.after_hook("Battle::Scene", :pbUpdateSpeakerWindows, :optional => true) do |scene, _ret, _args|
  PokeAccess.lead_with_name_window(PokeAccess.sprite(scene, "nameWindow"))
end
