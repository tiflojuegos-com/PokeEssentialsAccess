# Bezier's Pokemon Follow, the follower of Armonía, Perseida and Vitro: talked to, it shows a balloon (followAnimation) over
# its head before the line it says. The balloon leads that line, by the constant that holds the number of its animation:
# Bezier's own FOLLOW_EMO_* or the Emo_* of the games that write their own lines.
module PokeAccess
  module BezierFollower
    BALLOONS = {
      :Emo_Happy => :folp_emote_happy, :Emo_Normal => :folp_emote_ellipsis, :Emo_Hate => :folp_emote_angry,
      :Emo_Poison => :folp_emote_drop, :Emo_sing => :folp_emote_music, :Emo_love => :folp_emote_heart,
      :Emo_Question => :folp_emote_question, :Emo_Surprise1 => :folp_emote_exclaim, :Emo_Surprise2 => :folp_emote_shock,
      :Emo_Sad => :folp_emote_tears, :FOLLOW_EMO_QUESTION => :folp_emote_question, :FOLLOW_EMO_EXCLAIM => :folp_emote_exclaim
    }

    # Runs a talk, the block; a balloon with no line after it leads nothing later.
    def self.talk
      yield
    ensure
      PokeAccess.before_next_line(nil)
    end

    # The balloon an animation draws leads the next line.
    def self.balloon(id)
      name = BALLOONS.keys.find { |const| PokeAccess.const_at(const.to_s) == id }
      PokeAccess.before_next_line(PokeAccess::I18n.t(BALLOONS[name])) if name
    end
  end
end

PokeAccess::Hooks.wrap_kernel("talk_to_pokemon", "bezier_follower_talk", :around) do |_args, call_next|
  PokeAccess::BezierFollower.talk { call_next.call }
end
PokeAccess::Hooks.wrap_kernel("followAnimation", "bezier_follower_balloon", :before) do |args, _r|
  PokeAccess::BezierFollower.balloon(args[0])
end
