# The message methods of La Base de Sky's battle scene, as Royal and World Frontier ship them too: each waits a second
# for a brief message still up, then hands its own, in the scene's colours, to pbMessageDisplay. waited counts those
# seconds, for the mod's clock (clocked).
module SkyMessages
  class << self
    attr_accessor :waited

    # Runs the block with the mod's clock at the seconds the scene waits.
    def clocked
      real = PokeAccess.method(:clock)
      self.waited = 1000.0
      PokeAccess.define_singleton_method(:clock) { SkyMessages.waited }
      yield
    ensure
      PokeAccess.define_singleton_method(:clock, real)
    end
  end

  def pbDisplayMessage(msg, brief = false)
    hand_over(msg)
    @brief = brief
  end
  alias pbDisplay pbDisplayMessage

  def pbDisplayPausedMessage(msg); hand_over(msg + "\1"); end

  def pbShowCommands(msg, _commands, default_value)
    hand_over(msg)
    default_value
  end

  private

  def hand_over(msg)
    SkyMessages.waited += 1.0 if @brief
    @brief = false
    pbMessageDisplay(nil, "<c3=F8F8F8,505058>" + msg, true, proc { |_w| })
  end
end
