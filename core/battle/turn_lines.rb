module PokeAccess
  # The info keys during a turn or the final battle sequence: both say the last line, between messages too, and what
  # they said before comes back as the phase ends.
  module TurnLines
    # Runs a phase of a turn (the block); one run from within another is part of it. The closing phase starts on the
    # last line of that battle's attack, which is still the latest news until its first message.
    def self.phase(battle, closing = false)
      return yield if @playing
      carried = closing ? PokeAccess.ivar(battle, :@access_attack_line) : nil
      battle.instance_variable_set(:@access_attack_line, nil)
      PokeAccess::Info.kept do
        begin
          @playing = true
          @seen = PokeAccess::Info.stamp
          take(carried)
          result = yield
          battle.instance_variable_set(:@access_attack_line, @line) unless closing
          result
        ensure
          @playing = @line = nil
        end
      end
    end

    # Puts a line of the fight on both info keys, whatever they said; nothing for a blank one or outside a phase.
    def self.take(line)
      return if !@playing || line.to_s.strip.empty?
      @line = line
      PokeAccess::Info.set_info(:text, line, line)
      @seen = PokeAccess::Info.stamp
    end

    # Shows a message of the fight (the block) with its line on both info keys, which keep it afterwards, or that of a
    # message shown from within it.
    def self.showing(line, &message)
      take(line)
      result = PokeAccess::Info.while_shown(line, &message)
      take(@line)
      result
    end

    # A line said: the fight's own are taken, but not once a screen opened over it (the party for a replacement, a move
    # to forget) has put its own on the keys, whose lines are filed under the battle too.
    def self.heard(msg)
      return unless @playing && msg.category == :battle && !msg.interrupt
      take(msg.text) if PokeAccess::Info.stamp == @seen
    end
  end
end

PokeAccess::Speech.observe(:turn_lines) { |msg| PokeAccess::TurnLines.heard(msg) }

# Each era's battle class, and the online one that is no subclass of it.
["PokeBattle_Battle", "PokeBattle_OnlineBattle", "Battle"].each do |cname|
  # Some games throw as soon as the player registers the item, before the attack phase.
  # A throw inside the attack already shares the surrounding phase.
  [:pbAttackPhase, :pbThrowPokeBall].each do |method|
    PokeAccess::Hooks.around_hook(cname, method, :optional => true) do |battle, nxt, _a|
      PokeAccess::TurnLines.phase(battle) { nxt.call }
    end
  end
  [:pbEndOfRoundPhase, :pbEndOfBattle].each do |method|
    PokeAccess::Hooks.around_hook(cname, method, :optional => true) do |battle, nxt, _a|
      PokeAccess::TurnLines.phase(battle, true) { nxt.call }
    end
  end
end