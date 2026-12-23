# End of Turn Skipper, which keeps the messages of a round's end off the screen: what is lost and gained is said as in any
# battle, and the status a box takes or drops, which no message tells, once the round is over. A game that turns its
# notifications on gathers those messages in boxes at the side, said as they come up.
module PokeAccess
  module EotSkipper
    # Runs a round's end, the block, and says the boxes it changed where its messages were kept back.
    def self.round_end(battle)
      return yield unless silent?(battle)
      before = statuses(battle)
      ret = yield
      say_changes(before, statuses(battle))
      ret
    end

    # Whether a round's end shows no message here: in every battle (END_OF_TURN 2) or in all but single ones (1), without
    # the notifications.
    def self.silent?(battle)
      return false if PokeAccess.const_at("EOR_NOTIFICATIONS")
      mode = PokeAccess.const_at("END_OF_TURN")
      mode == 2 || (mode == 1 && !battle.singleBattle?)
    end

    # The status each standing battler's box draws, by its place, beside the Pokemon it is.
    def self.statuses(battle)
      out = {}
      battle.battlers.each_with_index do |b, i|
        out[i] = [b.pokemon, PokeAccess::Battle.shown_status(b), b.name] if b && b.pokemon && !b.fainted?
      end
      out
    rescue StandardError => e
      PokeAccess.swallowed(e)
      {}
    end

    # Says, queued, the boxes of the same Pokemon whose status is another one now.
    def self.say_changes(before, after)
      after.keys.sort.each do |i|
        pokemon, status, name = after[i]
        was = before[i]
        next unless was && was[0].equal?(pokemon) && was[1] != status
        key = status ? :eot_status : :eot_cured
        PokeAccess.speak(PokeAccess::I18n.t(key, :name => name, :status => status), false)
      end
    end
  end
end

PokeAccess::Hooks.around_hook("Battle", :pbEndOfRoundPhase, :optional => true) do |battle, nxt, _args|
  PokeAccess::EotSkipper.round_end(battle) { nxt.call }
end
PokeAccess::Hooks.before_hook("Battle::Scene", :pbShowEndOfTurnEffects, :optional => true) do |_scene, args|
  lines = args[1].compact.map { |e| (e.is_a?(Hash) ? e[:text] : e).to_s }
  PokeAccess.speak(PokeAccess.sentences(lines), false) unless lines.empty?
end
