# Infinite Fusion's Mystery Gift (games/infinitefusion_common/mystery_gift.rb): the gift chosen, a name its sender gave,
# comes down as a picture that no text names; it is said as the list closes on it, among the gifts not received yet.

# The game's download, down to its reading of the file, its list and what it does with the gift chosen.
def downloadMysteryGifts(_url, _sprites, _viewport, trainer)
  pending = pbMysteryGiftReadFromJson("{}", trainer).reject { |g| trainer.mystery_gifts.any? { |j| j[0] == g[0] } }
  until pending.empty?
    picked = pbShowCommands(nil, pending.map { |g| g[3] } + ["Cancel"], -1)
    break if picked == -1 || picked == pending.length
    PokeAccess.say_dialogue("The gift has been received! #{pending[picked][0]}")
    trainer.mystery_gifts.push(pending.delete_at(picked))
  end
end

def pbMysteryGiftReadFromJson(_json, _trainer); IfMysteryGiftGdTest.online; end

def pbShowCommands(*_args); IfMysteryGiftGdTest.picks.shift; end

class IfMysteryGiftGdTest < PokeAccessTest
  PATH = File.join(Harness::ROOT, "games", "infinitefusion_common", "mystery_gift.rb")
  Trainer = Struct.new(:mystery_gifts)
  Pokemon = Struct.new(:species)
  Hat = Struct.new(:id)

  class << self
    # What the file brings, and the rows the player takes in turn.
    attr_accessor :online, :picks

    # Evaluates the profile file once, as boot does, its hooks bound to the functions above, and takes the list's
    # function back from Object: left there, it would pass for a method of every scene another test binds.
    def load_profile
      eval(Harness.source(PATH), TOPLEVEL_BINDING, PATH)
      names = Object.instance_methods(false).concat(Object.private_instance_methods(false)).grep(/\ApbShowCommands/)
      @lent = names.uniq.map { |m| [m, Object.instance_method(m)] }
      take_back
    end

    def lend; @lent.each { |m, body| Object.send(:define_method, m, body) }; end
    def take_back; @lent.each { |m, _body| Object.send(:remove_method, m) }; end
  end
  load_profile

  def setup
    super
    self.class.lend
  end

  def teardown
    self.class.take_back
    super
  end

  # The game's data, every species and item named after its id.
  module Names
    def self.available?; true; end
    def self.species_name(id); "name of #{id}"; end
    def self.item_name(id); "name of #{id}"; end
  end

  test "each gift chosen says what its picture shows, before the message that takes it" do
    with_names do
      download([["1", 1, :POTION, "Welcome"], ["2", 0, Pokemon.new(:PIKACHU), "Event"], ["3", 0, Hat.new("santa_hat"), "Xmas"]],
               [1, 1, -1], [["9"]])
    end
    assert_equal ["name of PIKACHU", "The gift has been received! 2",
                  PokeAccess::I18n.t(:if_gift_hat, :name => "santa hat"), "The gift has been received! 3"], SpeakCapture.lines
  end

  test "the list leaves out what was received, and a gift named as its content is not said twice" do
    with_names do
      download([["1", 1, :POTION, "Welcome"], ["2", 1, :ORAN, "Name of ORAN"]], [0, -1], [["1"]])
    end
    assert_equal ["The gift has been received! 2"], SpeakCapture.lines
  end

  test "a list closed without choosing, or one of anything else, says nothing" do
    download([["1", 1, :POTION, "Welcome"]], [-1], [])
    self.class.picks = [0]
    pbShowCommands(nil, %w[Yes No], -1)
    assert_nothing_spoken
  end

  private

  def download(online, picks, received)
    self.class.online = online
    self.class.picks = picks
    downloadMysteryGifts("url", {}, nil, Trainer.new(received))
  end

  # Runs the block with the names above.
  def with_names(&block); Harness.with_provider(Names, 30, &block); end
end
