module PokeAccess
  # Decades took out many of a battle's messages and left their animation alone to tell it: a move stopped by a shield, a
  # turn lost to the ice or to drowsiness, the weather and the terrain that start, a wild Pokémon that is caught.
  module DecadesUnsaid
    # The animations of a shield that stops a move with no message under it, and that no other scene plays.
    SHIELDS = %w[KingsShield SpikyShield BanefulBunker Obstruct]
    # The states that can take a turn away with no message: the ones the others lose say so themselves.
    LOST_TURN = [:FROZEN, :DROWSY]

    # What an animation of the battle, common to many moves, tells by itself, or nil, as with the animations off.
    # param name the animation's, user the battler it plays on
    def self.animation_line(battle, name, user)
      return nil if name.nil? || !PokeAccess.ivar(battle, :@showAnims) || (battle.pbSpeedyEndOfRound? rescue false)
      return shield_line(user) if user && (SHIELDS.include?(name) || plain_shield?(name, user))
      return nil if user
      field = PokeAccess.ivar(battle, :@field)
      weather, terrain = field.weather, field.terrain
      if animation_of(:BattleWeather, weather) == name
        PokeAccess::I18n.t(:bt_weather, :w => PokeAccess::Battle.weather_name(weather))
      elsif animation_of(:BattleTerrain, terrain) == name
        PokeAccess::Battle.terrain_name(terrain)
      end
    end

    # Whether the animation is Protect's over who used it; Max Guard, which plays it too, writes its message.
    def self.plain_shield?(name, user)
      name == "Protect" && (user.effects[PBEffects::Protect] ? true : false)
    end

    def self.shield_line(user); PokeAccess::I18n.t(:dec_shielded, :name => user.pbThis); end

    # The animation a weather or a terrain starts with, or nil for none.
    def self.animation_of(kind, id)
      data = GameData.const_get(kind).try_get(id)
      data ? data.animation : nil
    end

    # Says, queued, a turn a battler loses to its state.
    def self.lost_turn(battler)
      return unless LOST_TURN.include?(battler.status)
      line = PokeAccess::I18n.t(:dec_lost_turn, :name => battler.pbThis, :status => PokeAccess::Battle.shown_status(battler))
      PokeAccess.speak(line, false)
    end

    # Keeps the battler a ball is thrown at.
    def self.aimed(scene, target)
      @target = PokeAccess.ivar(scene, :@battle).battlers[target]
    end

    # Says, queued, that battler once the ball has closed on it for good.
    def self.caught
      PokeAccess.speak(PokeAccess::I18n.t(:dec_caught, :name => @target.name), false) if @target
      @target = nil
    end
  end
end

PokeAccess::Game.define("decades") do
  before("Battle", :pbCommonAnimation) do |battle, args|
    line = PokeAccess::DecadesUnsaid.animation_line(battle, args[0], args[1])
    PokeAccess.speak(line, false) if line
  end
  before("Battle::Battler", :pbContinueStatus) { |battler, _args| PokeAccess::DecadesUnsaid.lost_turn(battler) }
  before("Battle::Scene", :pbThrow) { |scene, args| PokeAccess::DecadesUnsaid.aimed(scene, args[3]) }
  before("Battle::Scene", :pbThrowSuccess) { |_scene, _args| PokeAccess::DecadesUnsaid.caught }
end
