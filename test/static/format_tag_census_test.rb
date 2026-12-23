# The tags PokeAccess.clean takes out are the ones the games do (format_tag_census.txt), no more, since any other words
# in angle brackets are painted; the rest of the census is taken out by the reader of the one text that holds it, or
# never reaches the mod.
require File.expand_path("build_format_tag_census", File.dirname(__FILE__))

class FormatTagCensusTest < PokeAccessTest
  FUSION = %w[infinitefusion infinitefusion_hoenn].freeze
  SHARED_CREDITS = %w[desolation reborn rejuvenation].freeze
  # The tags one text alone holds, with the games that take them and the reader that does. Desolation never runs its
  # credits, and Rejuvenation's stop on an error.
  READERS = { "<char>" => [%w[rejuvenation], "games/rejuvenation/message_codes.rb"],
              "<nolog>" => [%w[rejuvenation], "games/rejuvenation/message_codes.rb"],
              "<title>" => [FUSION, "games/infinitefusion_common/sprite_credits.rb"],
              "<tab>" => [%w[vitro], "games/vitro/credits.rb"],
              "<l>" => [SHARED_CREDITS, "games/reborn/credits.rb"],
              "<a>" => [SHARED_CREDITS, "games/reborn/credits.rb"],
              "<left>" => [SHARED_CREDITS, "games/reborn/credits.rb"],
              "<right>" => [SHARED_CREDITS, "games/reborn/credits.rb"],
              "<t>" => [SHARED_CREDITS + %w[worldfrontier], "games/worldfrontier/credits.rb"],
              "<h>" => [SHARED_CREDITS + %w[worldfrontier], "games/worldfrontier/credits.rb"] }.freeze
  # The tags a game fills in with a name before it shows the text, or hands from one of its functions to another.
  FILLED = { "<awn_move2>" => %w[vitro] }.merge(
    %w[player_name body_pokemon caught_pokemon evolved_pokemon fused_pokemon head_pokemon reversed_pokemon
       unevolved_pokemon unfused_pokemon unreversed_pokemon].to_h { |name| ["<#{name}>", FUSION] }
  ).freeze
  # The arrows Infinite Fusion's messages would draw, which no text of its two games writes.
  UNWRITTEN = %w[up down left right].to_h { |way| ["<arr_#{way}>", FUSION] }.freeze
  ELSEWHERE = READERS.transform_values(&:first).merge(FILLED, UNWRITTEN).freeze

  test "takes out the tags the games' text drawing does, and no other" do
    assert_operator census.length, :>, 40, "the census loaded"
    assert_equal (census.keys - ELSEWHERE.keys).sort, FormatTags.taken(PokeAccess::FORMAT_TAG.source, true).sort
  end

  test "takes each tag out opened, closed, with a value and in capitals, leaving whole the words around it" do
    wrong = (census.keys - ELSEWHERE.keys).map { |tag| forms(tag) }.flatten.reject do |form|
      gap = form =~ /br/i ? " " : ""
      PokeAccess.clean("Hola#{form}Ana") == "Hola#{gap}Ana"
    end
    assert_equal [], wrong
  end

  test "keeps the words a game paints in angle brackets, though they open with a tag's letters" do
    ["<No humans allowed!>", "<I love my human very much!>", "<Dive just east of this clearing.>", "<El Durmiente>",
     "<M A N A>", "<b >", "<c2 notebook = 099367c>", "<brown>", "<sí>"].each do |words|
      assert_equal "Lee #{words} aquí", PokeAccess.clean("Lee #{words} aquí"), words
    end
  end

  test "leaves to the reader named each tag that one text alone holds" do
    ELSEWHERE.each { |tag, games| assert_equal games.sort, census[tag].sort, tag }
    READERS.each do |tag, (_games, file)|
      name = tag[1...-1]
      assert_match(/#{name}|\[[a-z]*#{name}[a-z]*\]/i, File.read(File.join(Harness::ROOT, file)), "#{tag} in #{file}")
    end
  end

  test "reads a pattern as the tags it takes, whichever way it is written" do
    { ['<(\/?)([Cc]|[Cc][2]|[Oo][Uu][Tt][Ll][Nn])(\s*\=\s*([^>]*))?>', true] => %w[<c> <c2> <outln>],
      ['<\/c3>', true] => %w[<c3>], ['<fs=[0-9]+>', true] => %w[<fs>], ['\A<title>(.*)\z', true] => %w[<title>],
      ['(?:\\\\(w|f)\[([^\]]*)\])|<nolog>', true] => %w[<nolog>], ["<PLAYER_NAME>", false] => %w[<player_name>],
      ["<<n>>", false] => [], ['<[^>]*>', true] => [], ["<", false] => [] }.each do |(source, regex), want|
      assert_equal want, FormatTags.taken(source, regex), source
    end
  end

  private

  def census
    @census ||= CodeCensus.load("format_tag_census.txt")
  end

  # A tag as a text writes it: opened, closed, with a value, spaced from it, and in capitals.
  def forms(tag)
    name = tag[1...-1]
    ["<#{name}>", "</#{name}>", "<#{name}=1,F8F8F8>", "<#{name} = 22>", "<#{name.upcase}>", "</#{name.upcase}>"]
  end
end
