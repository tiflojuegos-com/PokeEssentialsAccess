# [MUI] Improved Field Skills (plugins/field_skills.rb): the party menu's blue "HM Skills" row leads to a list and is no
# move, while the list's own rows are said by their colour.
class FieldSkillsGdTest < PokeAccessTest
  # The party menu's window as the plugin fills it: each row's text and, where it has one, its colour.
  class Window < Window_CommandPokemonColor
    def initialize(commands)
      @colorKey = commands.map { |c| c.is_a?(Array) ? c[1] : nil }
      super(commands.map { |c| c.is_a?(Array) ? c[0] : c })
    end
  end

  test "the plugin's own row is said plain, for all its blue" do
    with_handlers(:field_skill => { "name" => "HM Skills" }) do
      assert_equal ["Summary", "HM Skills", "Cut, #{field}"], rows("Summary", ["HM Skills", :Blue], ["Cut", :Blue])
    end
  end

  test "a row whose name the plugin builds is known too" do
    with_handlers(:field_skill => { "name" => proc { "Skills" } }) do
      assert_equal ["Skills"], rows(["Skills", :Blue])
    end
  end

  test "its list says a move by its blue, and one that cannot be used now by its grey" do
    with_handlers(:field_skill => { "name" => "HM Skills" }) do
      assert_equal ["Fly, #{field}", "Dive, #{PokeAccess::I18n.t(:mn_field_move_off)}"], rows(["Fly", :Blue], ["Dive", :Gray])
    end
  end

  test "with no such row in the menu every blue row is a move" do
    with_handlers({}) { assert_equal ["HM Skills, #{field}"], rows(["HM Skills", :Blue]) }
  end

  private

  def field; PokeAccess::I18n.t(:mn_field_move); end

  def rows(*commands)
    win = Window.new(commands)
    (0...commands.length).map do |i|
      win.index = i
      PokeAccess::Menus.focused_text(win)
    end
  end

  # Runs the block with the party menu's handlers these, the engine's MenuHandlers (or none) put back after.
  def with_handlers(handlers)
    had = Object.const_defined?(:MenuHandlers) ? Object.send(:remove_const, :MenuHandlers) : nil
    mod = Module.new
    mod.define_singleton_method(:each) { |menu, &blk| handlers.each { |k, v| blk.call(k, v) } if menu == :party_menu }
    Object.const_set(:MenuHandlers, mod)
    yield
  ensure
    Object.send(:remove_const, :MenuHandlers) if Object.const_defined?(:MenuHandlers)
    Object.const_set(:MenuHandlers, had) if had
  end
end
