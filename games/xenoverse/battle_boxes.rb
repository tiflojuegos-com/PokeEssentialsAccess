module PokeAccess
  # The databox of 0177_EliteBattle_UI (NextGenDataBox): the ball by a wild foe already caught, a shiny's golden name and
  # the Mega symbol, drawn as pictures core's databox reading never sees; and a boss's box (0196_BossBattle), whose HP
  # fills several bars one after another, with a mark for each one left.
  module XenoverseBattleBoxes
    # Keeps the marks a box has just drawn on its battler, by the names core knows the stock pictures by.
    def self.refreshed(box)
      return unless PokeAccess.ivar(box, :@loaded)
      battler = PokeAccess.ivar(box, :@battler)
      return unless battler
      wild = !(PokeAccess.ivar(PokeAccess.ivar(box, :@scene), :@battle).opponent rescue nil)
      icons = []
      icons.push("battleBoxOwned") if wild && !PokeAccess.ivar(box, :@playerpoke) && (battler.owned rescue false)
      icons.push("shiny") if golden?(box, battler)
      icons.push("battleMegaEvoBox") if (battler.isMega? rescue false)
      PokeAccess::Battle.note_marks(box, icons)
    end

    # Whether the box writes the name in gold: the Pokemon it shows, an Illusion's disguise among them, is shiny.
    def self.golden?(box, battler)
      shown = box.respond_to?(:getBattler, true) ? box.send(:getBattler, battler) : battler
      shown = shown.pokemon if shown.respond_to?(:pokemon) && shown.pokemon
      shown.isShiny? ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end

    # A boss's HP as its box shows it, [percentage of the bar in front, bars left after it]; nil for any other battler. The
    # percentage is rounded up, as the bar is drawn, so only a fainted boss has 0.
    def self.bars(battler)
      count = (battler.boss ? battler.hpMoltiplier.to_i : 0 rescue 0)
      total = battler.totalhp.to_i
      return nil unless count > 1 && total > 0
      hp = battler.hp.to_i * count
      return [0, 0] if hp <= 0
      left = (hp + total - 1) / total - 1
      [PokeAccess::Battle.percent_of(hp - left * total, total), left]
    end
  end
end

PokeAccess::Game.define("xenoverse") do
  after("NextGenDataBox", :refresh) { |box, _r, _a| PokeAccess::XenoverseBattleBoxes.refreshed(box) }
  override("PokeAccess::Battle", :shown_hp) do |_battle, original, args|
    bars = PokeAccess::XenoverseBattleBoxes.bars(args[0])
    next original.call unless bars
    PokeAccess::I18n.t(:xenoverse_boss_hp, :hp => PokeAccess::I18n.t(:bt_hp_pct, :n => bars[0]), :n => bars[1])
  end
end
