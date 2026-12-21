module PokeAccess
  # Tectonic's own rules for the field moves the route finder asks about. No move works in the field: the game defines
  # none of pbSurf, pbCut, pbRockSmash, pbStrength, pbWaterfall or pbDive. The Surfboard in the bag puts the player on
  # water while no dragon flame is carried (playerCanSurf?, Overworld/Surfing.rb); waterfalls are only slid down and
  # nobody dives (Game_Map#playerPassable?); the boulders are pushed with no move (pbPushThisEvent, a stock push
  # script) and pulled with the action button facing one, the player stepping back (check_event_trigger_there pulls
  # the events named pushboulder, all of them moved by pbPushThisEvent). Its obstacles take items, used up: a Dynamite
  # Stick for a dynamite rock, an Alloyed Blade for an alloyed sapling (DynamiteRocks.rb, AlloyedInteractions.rb). An
  # alloyed tree is no obstacle: felling it lays a log elsewhere (its self switch A), which the routes cross once it is
  # there, by the hop the log's own page makes.
  module TectonicFieldMoves
    # The item that stands for a move the routes ask about.
    ITEMS = { :SURF => :SURFBOARD }

    # Whether the player may go onto water now, as playerCanSurf? decides it but without its message.
    def self.surf?
      return false if (($PokemonGlobal.dragonFlamesCount.to_i > 0) rescue false)
      ($PokemonBag.pbHasItem?(:SURFBOARD) rescue false) ? true : false
    end

    # true / false for any field move: Surf by the Surfboard's rule, every other one never.
    def self.can?(move)
      move == :SURF ? surf? : false
    end

    # What the guide names for a move: the item that stands for it, or nil to keep the move's own name.
    def self.name(move)
      item = ITEMS[move]
      item ? PokeAccess::FieldMoves.item_name(item) : nil
    end
  end
end

PokeAccess::Game.define("tectonic") do
  override("PokeAccess::FieldMoves", :can?) { |_mod, _original, args| PokeAccess::TectonicFieldMoves.can?(args[0]) }
  override("PokeAccess::FieldMoves", :name) do |_mod, original, args|
    n = PokeAccess::TectonicFieldMoves.name(args[0])
    n.nil? || n.to_s.empty? ? original.call : n
  end
  pull_script(/\bpbPushThisEvent\b/)
  field_gate(/\bpbRockSmashDynamite\b/, :loc_rock_smash, :DYNAMITESTICK)
  field_gate(/\bcutDownAlloyedSapling\?/, :loc_bush, :ALLOYEDBLADE)
end
