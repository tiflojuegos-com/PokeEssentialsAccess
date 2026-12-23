# Every control code the games' message functions read (message_code_census.txt) is cleaned from before a word with that
# word left whole, glued to it or a space away, and the ones that write something say it. A code the shared cleaning
# does not know is worked out by its game's profile, or is one no text of the games that read it writes.
require File.expand_path("build_message_code_census", File.dirname(__FILE__))

class MessageCodeCensusTest < PokeAccessTest
  # What follows a code: a word as short as a code, whose loss turns the line round, and a long one.
  LINES = ["No puedes guardar tanto.", "I'm sorry.", "Depositaste 500."].freeze
  # What a code writes in its place, the player being Ana with 1500 and the variable 7 holding "Pikachu".
  SAYS = { "\\pn" => "Ana", "\\pnUpper" => "ANA", "\\pnLower" => "ana", "\\upn" => "ANA", "\\dpn" => "ana",
           "\\pm" => "1500", "\\v[n]" => "Pikachu", "\\@" => "a", "\\@a" => "a" }.freeze
  # The codes that open a name box: their parameter is said before the line.
  NAMES = %w[tg ta tb js dxn xn xna xnb xnc].map { |n| "\\#{n}[]" }.freeze
  # The codes only one game writes, with the profile that works each out.
  PROFILE = { "\\MP" => "perseida", "\\mp" => "perseida", "\\pfp" => "tectonic" }.freeze
  # The codes no text of the games that read them writes, left out for what else is written like them: words of another
  # game (\Appletun, \GScore!), or nothing.
  UNWRITTEN = { "\\ap" => %w[desolation reborn rejuvenation], "\\gsc" => %w[reborn], "\\egsc" => %w[reborn],
                "\\wskin[]" => %w[rejuvenation], "\\wskin{}" => %w[rejuvenation] }.freeze

  test "leaves whole the word after every code a game's message function reads" do
    codes = census.keys - PROFILE.keys - UNWRITTEN.keys
    assert_operator codes.length, :>, 80, "the census loaded"
    assert_equal [], as_ana { codes.map { |code| wrong(code) }.flatten }
  end

  test "keeps to one profile each code it works out, and to the games named those no text writes" do
    PROFILE.each { |code, profile| assert_equal [profile], census[code], code }
    UNWRITTEN.each { |code, games| assert_equal games, census[code], code }
  end

  test "reads a message regex as the codes it matches, whichever way it writes both cases" do
    { ['\\\\[Pp][Nn]', false] => ["\\pn"], ['\\\\[Pp][Nn]Upper', false] => ["\\pnUpper"], ['\\\\MP', false] => ["\\MP"],
      ['\\\\v\[([0-9]+)\]', true] => ["\\v[n]"], ['\\\\@a', true] => ["\\@a"], ['\\\\\\\\', false] => ["\\\\"],
      ['\\\\\[([0-9A-Fa-f]{8,8})\]', false] => ["\\[]"], ['\\\\c\[d([0-9]+)\]', true] => ["\\c[dn]"],
      ['\\\\wskin\{([^|}]*)\|([^|}]*)}', false] => ["\\wskin{}"], ['\A\s+', false] => [], ['<nolog>', true] => [],
      ['(?:\\\\([Ww][Tt]|[Xn][Nn])\[([^\]]*)\]|\\\\([Gg]|wu|\.|[\x5E])())', true] =>
        ["\\wt[]", "\\xn[]", "\\nn[]", "\\g", "\\wu", "\\.", "\\^"] }.each do |(source, any_case), want|
      assert_equal want, CodeRegex.codes(source, any_case), source
    end
  end

  test "reports a code that is said with the word written against it" do
    assert_equal ['\zz -> "zzNo puedes guardar tanto." for "\\\\zzNo puedes guardar tanto."',
                  '\zz -> "zzDepositaste 500." for "\\\\zzDepositaste 500."'],
                 wrong("\\zz").select { |line| line =~ /zz(?:No|Dep)/ && line !~ /ZZ/ }
  end

  private

  # The census as {code => the sources that read it}.
  def census
    @census ||= CodeCensus.load("message_code_census.txt")
  end

  # What is wrong with a code before each line, as "code -> what is said for what is written".
  def wrong(code)
    said = NAMES.include?(code) ? "Erika: " : SAYS[code].to_s
    written(code).product(["", " "], LINES).map do |form, space, line|
      got = PokeAccess.clean(form + space + line)
      want = (said + (said.end_with?(" ") ? "" : space) + line).strip
      got == want ? nil : "#{code} -> #{got.inspect} for #{(form + space + line).inspect}"
    end.compact
  end

  # A code as a message writes it, in small letters and in capitals where the game takes both.
  def written(code)
    shown = code.sub("[n]", "[7]").sub("[dn]", "[d7]").sub("[ln]", "[l7]").sub("{}", "{a|b}")
    shown = shown.sub("[]", code == "\\[]" ? "[FF00FF00]" : "[Erika]")
    name = shown[/\A\\[A-Za-z@]*/]
    capitals = name =~ /[A-Z]/ ? name.sub("pn", "PN") : name.upcase
    [shown, capitals + shown[name.length..-1].to_s].uniq
  end

  # The block's value with the player a girl named Ana with 1500, and Pikachu in the variable 7.
  def as_ana
    was = [$Trainer, $player, $game_variables[7]]
    $player = nil
    $Trainer = Struct.new(:name, :money) { def female?; true; end }.new("Ana", 1500)
    $game_variables[7] = "Pikachu"
    yield
  ensure
    $Trainer, $player, $game_variables[7] = was
  end
end
