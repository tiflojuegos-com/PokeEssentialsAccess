module PokeAccess
  # The move page's reordering (0223_NewSummary, pbMoveSelection), which no sprite marks: the move picked up keeps
  # standing out while the cursor leaves it.
  module XenoverseMoveOrder
    # Says the move that stays picked up once the cursor stands on another, each time it is picked up.
    def self.poll(scene)
      cursor = PokeAccess.sprite(scene, "movesel")
      pages = PokeAccess.ivar(scene, :@pages)
      return @held = nil unless cursor && cursor.visible && pages.is_a?(Hash) && !pages["move4"]
      out = (0...4).find { |i| pages["move#{i}"] && (pages["move#{i}"].color.alpha rescue 255) == 0 }
      held = out && out != cursor.index ? out : nil
      return if held == @held
      @held = held
      name = held ? PokeAccess::Summary.move_slot_name(PokeAccess.ivar(scene, :@pokemon), held) : nil
      PokeAccess.speak(PokeAccess::I18n.t(:sm_reorder, :name => name), false) if name
    end
  end
end

# The summary (0223_NewSummary) draws Stats, Moves and Memo on other pages than Essentials' and writes its paragraphs
# with drawTextExH: the shared summary reader speaks each page from what these pages paint, with its cursor, Pokemon and
# move details.
PokeAccess::Game.define("xenoverse") do
  before("PokemonSummaryScene", :drawPageTwo) do |_scene, _args|
    PokeAccess::PaintCapture.arm(:xenoverse_summary_stats)
  end
  before("PokemonSummaryScene", :drawPageFour) do |_scene, _args|
    PokeAccess::PaintCapture.arm(:xenoverse_summary_memo)
  end

  override("PokeAccess::Summary", :speak_page) do |_receiver, original, args|
    scene, pokemon, page = args
    if scene.is_a?(PokemonSummaryScene)
      case page
      when 2
        painted = PokeAccess::PaintCapture.take(:xenoverse_summary_stats)
        extras = PokeAccess::Summary.eviv_rows(pokemon) if pokemon
        text = PokeAccess::SummaryGen6.stats_text(pokemon, painted, extras)
        args[3] = PokeAccess::Summary.with_hints(text, painted)
      when 3
        args[3] = PokeAccess::Summary.moves_text(pokemon)
      when 4
        painted = PokeAccess::PaintCapture.laid_out(PokeAccess::PaintCapture.take_pairs(:xenoverse_summary_memo))
        args[3] = PokeAccess::Summary.painted_memo(painted) || PokeAccess::SummaryGen6.memo_text(pokemon)
      end
    end
    original.call
  end

  # The first page paints the original trainer in one colour, so it tells no sex, and the ID with no zeros before it.
  override("PokeAccess::Summary", :ot_sex) { |_mod, _original, _args| nil }
  override("PokeAccess::Summary", :ot_id) do |_mod, original, args|
    id = args[1] ? nil : PokeAccess.attr_of(args[0], :publicID)
    id ? id.to_s : original.call
  end

  # The first page draws one pokerus mark, beside any status, for the active kind and the cured one alike.
  override("PokeAccess::Summary", :pokerus_cured?) { |_mod, _original, _args| false }
  override("PokeAccess::Summary", :header_icons) do |_mod, original, args|
    party = PokeAccess::XenoverseParty
    icons = original.call
    word = PokeAccess::I18n.t(:pk_pokerus)
    pokerus = (args[0].pokerus rescue 0).to_i > 0 && !icons.split(", ").include?(word) ? word : nil
    marks = [pokerus, party.form_mark(args[0]), party.retro?(args[0]) ? PokeAccess::I18n.t(:xenoverse_retro) : nil]
    [icons].concat(marks).reject { |mark| mark.to_s.empty? }.join(", ")
  end

  # The egg page paints no marks.
  override("PokeAccess::Summary", :marks_line) do |_mod, original, args|
    PokeAccess::Summary.egg?(args[0]) ? nil : original.call
  end

  # The moves page draws no types of the Pokemon's own.
  override("PokeAccess::Summary", :detail_types) { |_mod, _original, _args| [] }
  override("PokeAccess::SummaryGen6", :move_detail_text) do |_mod, original, args|
    pokemon, id = args[1], args[2]
    move = (pokemon.moves.find { |m| m && m.id == id } rescue nil)
    PokeAccess::XenoverseHiddenPower.of(move, pokemon) if move
    original.call
  end
  after("PokemonSummaryScene", :pbUpdate) { |scene, _r, _a| PokeAccess::XenoverseMoveOrder.poll(scene) }

  kernel("drawTextExH", :before) do |args, _result|
    if PokeAccess::PaintCapture.armed?(:xenoverse_summary_stats) || PokeAccess::PaintCapture.armed?(:xenoverse_summary_memo)
      PokeAccess::PaintCapture.note(args[5], :dtex, args[1], args[2])
    end
  end
end
