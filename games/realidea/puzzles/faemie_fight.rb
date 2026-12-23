# The last fight of the story (map 269). After each round Faemie gives off flashes of a colour and six lights appear: the
# two of that colour go on (variables 167 blue, 168 yellow, 169 red), any other only brings one more fight. The editor
# calls the yellow ones red, so each light is named by the hue its page draws. Meanwhile bolts strike beside the player: the
# game marks where one will fall, without a sound, one or two tiles below its mark, so only a step down walks into it. They
# stop for each battle and start again after it: said as they first start, and from the first light on by the info key.
module PokeAccess
  module RealideaFaemie
    MAP = 269
    SHEET = "BolaLUZ"
    # The hue the sheet is drawn with => the light's name.
    HUES = { 240 => :rea_light_yellow, 20 => :rea_light_blue, 170 => :rea_light_red }
    # Each round: the switch it runs under, its flashes, the variable that counts its lights and the lights themselves.
    ROUNDS = [[476, :rea_flash_blue, 167, [10, 11]], [482, :rea_flash_yellow, 168, [3, 8]],
              [480, :rea_flash_red, 169, [13, 15]]]
    BOLTS = 474
    OVER = 484

    # A light's name by the hue it is drawn with, or nil for another event.
    def self.light(ev)
      hue = (ev.character_hue rescue nil) || (PokeAccess.ivar(ev, :@page).graphic.character_hue rescue nil)
      HUES[hue.to_i]
    end

    # True while the bolts fall.
    def self.bolts?
      $game_switches[BOLTS] ? true : false
    end

    # True before the first light of the fight is touched: the first round, with every light still there.
    def self.untouched?
      return false unless $game_switches[ROUNDS[0][0]]
      ROUNDS.none? { |round| round[3].any? { |id| $game_self_switches[[MAP, id, "A"]] } }
    end
  end
end

PokeAccess::Game.define("realidea") do
  faemie = PokeAccess::RealideaFaemie
  mechanic(:state, faemie::MAP) do
    auto
    name [3, 8, 10, 11, 13, 15], lambda { |ev| faemie.light(ev) }
    faemie::ROUNDS.each do |switch, flash, var, lights|
      phase(lambda { $game_switches[switch] }, :title => flash, :quiet => true, :hint => :rea_faemie_hint,
            :progress => { :var => var, :of => lights.length, :label => :rea_faemie_lights })
    end
    solved(nil, :quiet => true) { $game_switches[faemie::OVER] }
  end
  mechanic(:state, faemie::MAP, :part => :bolts) do
    phase lambda { faemie.bolts? && faemie.untouched? }, :title => :rea_faemie_bolts
    phase lambda { faemie.bolts? }, :title => :rea_faemie_bolts, :quiet => true
  end
end
