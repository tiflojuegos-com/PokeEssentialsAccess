# The contest face of the Pokemon summary, which the games' copy of the TDW Pokemon Contests plugin (014_Summary.rb) opens on
# the map it takes for its contest lobby: Hoenn's Contest Hall and, in Kanto, the Saffron Hotel. Its third page shows the
# conditions and its fourth the moves with their contest data, both as bars and icons.
module PokeAccess
  module ContestFace
    # The condition labels the contest page paints through the game's _INTL, in drawing order.
    CONDITION_LABELS = %w[Cool Beauty Cute Smart Tough]
    CONDITION_MAX = 255

    # Whether a summary scene is showing its contest face.
    def self.contest_page?(scene)
      PokeAccess.ivar(scene, :@contestpage) ? true : false
    end

    # The summary's third page on its contest face: each painted condition label with its value, flagged where the
    # page draws the max icon.
    def self.conditions_text(pk)
      values = [pk.cool, pk.beauty, pk.cute, pk.smart, pk.tough]
      rows = CONDITION_LABELS.zip(values).map do |label, v|
        word = "#{_INTL(label)} #{v.to_i}"
        v.to_i >= CONDITION_MAX ? "#{word} #{PokeAccess::I18n.t(:cnd_max)}" : word
      end
      PokeAccess::I18n.t(:pbk_conditions, :list => rows.join(", "))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The contest category a move's icon shows, by the game's own name; nil for a move no contest takes.
    def self.category_name(data)
      return nil unless (data.contest_can_be_used? rescue false)
      (::GameData::ContestType.get(data.contest_type).name rescue nil)
    end

    # The appeal and jamming hearts a move's detail draws, [appeal, jam]; both 0 for a move no contest takes.
    def self.hearts_of(data)
      return [0, 0] unless (data.contest_can_be_used? rescue false)
      [(data.contest_hearts rescue 0).to_i, (data.contest_jam rescue 0).to_i]
    end

    # What a move's contest-type icon gives, from medium: its category, or, for a move no contest takes (whose icon
    # reads "???"), the contest description the game gives it, which says so.
    def self.category_part(data)
      cat = category_name(data)
      [cat ? PokeAccess::I18n.t(:if2_ct_category, :t => cat) : description(data), :medium]
    end

    # A move's contest parts from its category on, at the levels a move reading gives power and accuracy.
    def self.detail_parts(data)
      appeal, jam = hearts_of(data)
      [category_part(data), [PokeAccess::I18n.t(:if2_ct_appeal, :n => appeal), :full],
       [PokeAccess::I18n.t(:if2_ct_jam, :n => jam), :full]]
    end

    # The contest description a move's detail paints.
    def self.description(data)
      PokeAccess.clean((data.contest_description rescue "").to_s)
    end

    # The contest description in full, unless the category part has said it already.
    def self.description_part(data)
      category_name(data) ? [description(data), :full] : nil
    end

    # The summary's fourth page on its contest face: each move with its contest category (or the line saying no
    # contest takes it) and its pp.
    def self.moves_text(pk)
      out = []
      (pk.moves rescue []).each do |m|
        id = m ? PokeAccess::MoveInfo.id_of(m) : nil
        next unless PokeAccess::MoveInfo.real_id?(id)
        data = (::GameData::Move.get(id) rescue nil)
        parts = [[(m.name rescue id.to_s).to_s, :brief]]
        parts.push(category_part(data)) if data
        pp = (m.pp rescue nil)
        tot = PokeAccess.attr_of(m, :total_pp, :totalpp)
        parts.push([PokeAccess::I18n.t(:mv_pp, :pp => pp, :tot => tot), :brief]) if pp && tot
        out.push(PokeAccess::Verbosity.line(:summary_move, parts, ". "))
      end
      out.empty? ? PokeAccess::I18n.t(:sm_no_moves) : PokeAccess::I18n.t(:sm_moves, :list => out.join(", "))
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The focused move on the contest face of the moves page: name, category, hearts, pp and contest description,
    # at the summary move reading's level; the info key keeps it whole.
    def self.summary_move(move)
      id = PokeAccess::MoveInfo.id_of(move)
      data = (::GameData::Move.get(id) rescue nil)
      return nil unless data
      parts = [[(move.name rescue data.name).to_s, :brief]].concat(detail_parts(data))
      pp = (move.pp rescue nil)
      tot = PokeAccess.attr_of(move, :total_pp, :totalpp)
      parts.push([PokeAccess::I18n.t(:mv_pp, :pp => pp, :tot => tot), :brief]) if pp && tot
      desc = description_part(data)
      parts.push(desc) if desc
      PokeAccess::Verbosity.info_line(:summary_move, parts, ". ")
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

PokeAccess::Game.define("infinitefusion_common") do
  override("PokeAccess::SummaryGameData", :legacy_page_text) do |_mod, original, args|
    pk, page, _memo, _painted, scene = args
    if PokeAccess::ContestFace.contest_page?(scene) && page == 3
      PokeAccess::ContestFace.conditions_text(pk)
    elsif PokeAccess::ContestFace.contest_page?(scene) && page == 4
      PokeAccess::ContestFace.moves_text(pk)
    else
      original.call
    end
  end

  override("PokeAccess::SummaryV21", :speak_move) do |_mod, original, args|
    scene, move = args
    if move && PokeAccess::ContestFace.contest_page?(scene)
      PokeAccess.speak(PokeAccess::ContestFace.summary_move(move), true)
    else
      original.call
    end
  end
end
