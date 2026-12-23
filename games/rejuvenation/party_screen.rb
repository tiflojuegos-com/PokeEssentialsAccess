module PokeAccess
  # What Rejuvenation's party screen paints past the stock panels: the picture with the key of its auto-heal, and the
  # grey panel of a Pokemon taken out of the battle, which one left unusable paints with no HP nor state.
  module RejuvParty
    # Notes whether the screen opens with the auto-heal picture.
    # param args pbStartScene's, its keywords last
    def self.opening(scene, args)
      opts = args.last
      scene.instance_variable_set(:@access_autoheal, opts.is_a?(Hash) && opts[:autoheal] ? true : false)
    end

    # Says the picture's key once, behind the member the cursor opens on.
    def self.hint(scene)
      return unless PokeAccess.ivar(scene, :@access_autoheal)
      scene.instance_variable_set(:@access_autoheal, false)
      return unless PokeAccess::Verbosity.hints?
      PokeAccess.speak(PokeAccess::I18n.t(:rj_autoheal, :key => PokeAccess::KeyHints.key(:l, "Q")), false, :menu)
    end

    # A member's line with the word for its grey panel.
    # param args Party.member_line's, changed in place
    def self.line(args)
      pk = args[0]
      word = PokeAccess::I18n.t(:rj_out_of_battle)
      if (pk.unusable rescue false)
        args[1] = (args[1] || {}).dup.merge!(:annotation => word)
        return yield
      end
      (pk.stolen rescue false) ? "#{yield}, #{word}" : yield
    end
  end
end

PokeAccess::Game.define("rejuvenation") do
  before("PokemonScreen_Scene", :pbStartScene, :optional => true) do |scene, args|
    PokeAccess::RejuvParty.opening(scene, args)
  end

  before("PokemonScreen_Scene", :pbChoosePokemon, :optional => true) { |scene, _a| PokeAccess::RejuvParty.hint(scene) }

  override("PokeAccess::Party", :member_line) do |_mod, original, args|
    PokeAccess::RejuvParty.line(args) { original.call }
  end
end
