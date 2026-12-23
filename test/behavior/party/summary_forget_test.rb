# The gen-6 summary's move details and its move-to-forget scene; the cases are in forget_move_cases.rb.
require File.expand_path("forget_move_cases", File.dirname(__FILE__))

class SummaryForgetTest < PokeAccessTest
  Move = Struct.new(:id, :pp, :totalpp)

  ForgetMoveCases.define(self, PokemonSummaryScene, PokemonSummary, 80, 0)

  private

  # A Pokemon of the gen-6 types 3 and 4 knowing moves 33 (3 of 35 PP) and 85 (15 of 15).
  def pika
    pk = typeless
    def pk.type1; 3; end
    def pk.type2; 4; end
    pk
  end

  # The same Pokemon with no types.
  def typeless
    Poke.build(:name => "Pika", :moves => [Move.new(33, 3, 35), Move.new(85, 15, 15)])
  end

  # A move's detail as the summary's move cursor reads it.
  def detail(pk, slot)
    PokeAccess::Info.move_by_id_info(pk, pk.moves[slot].id, :summary_move)
  end

  # Redraws the detail of a slot, as the cursor reaching it does.
  def draw(scene, pk, slot)
    scene.drawSelectedMove(pk, 0, pk.moves[slot].id)
  end
end
