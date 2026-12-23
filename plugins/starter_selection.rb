# shiney570's Advanced Starter Selection (PokemonStarterSelection): three pictures to move between, then pressBall
# fades in the starter's name and types and asks whether to take it.
module PokeAccess
  module StarterSelection
    # The starter under the cursor by name, the picture it stands for; from @data, since @pokemon still holds the
    # previous ball. Its types stay unsaid: the screen paints them at opacity 0 until pressBall.
    def self.moved(scene)
      sel = PokeAccess.ivar(scene, :@select)
      back = PokeAccess::Cursor.again?(scene, :starter_sel)
      return unless PokeAccess::Cursor.changed?(scene, :starter_sel, sel)
      data = PokeAccess.ivar(scene, :@data)
      pkmn = data.is_a?(Hash) ? data["pkmn_#{sel}"] : nil
      name = pkmn ? (pkmn.name rescue nil) : nil
      return if name.nil? || name.to_s.empty?
      parts = [[name.to_s, :brief]]
      PokeAccess::Info.set_info(:pokemon, pkmn, PokeAccess::Verbosity.full_line(parts))
      PokeAccess.speak_clean(PokeAccess::Verbosity.line(:pokemon_choice, parts), !back)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Runs a frame of the choice (the block), whose question may be answered with a No: the picture under the cursor is
    # due again then, and not once a starter is taken, which closes the screen.
    def self.frame(scene)
      before = PokeAccess.spoken_seq
      result = yield
      select = PokeAccess.sprite(scene, "select")
      asked = PokeAccess.spoken_seq != before && select && !select.disposed?
      PokeAccess::Cursor.again(scene, :starter_sel) if asked
      moved(scene)
      result
    end

    # The types pressBall fades in with the name, said from medium ahead of its question, which names the starter.
    def self.shown(scene)
      pkmn = PokeAccess.ivar(scene, :@pokemon)
      return unless pkmn
      types = (PokeAccess::Data.pokemon_types(pkmn) rescue []).join("/")
      name = (pkmn.name rescue nil).to_s
      PokeAccess::Info.set_info(:pokemon, pkmn, PokeAccess::Verbosity.full_line([[name, :brief], [types, :medium]]))
      t = PokeAccess::Verbosity.line(:pokemon_choice, [[types, :medium]])
      PokeAccess.speak_clean(t, false) unless t.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end
  end
end

# Around: gettinginput runs pressBall, whose confirm window and naming screen a guarded hook would drop as nested.
PokeAccess::Hooks.around_hook("PokemonStarterSelection", :gettinginput, :optional => true) do |scene, nxt, _args|
  PokeAccess::StarterSelection.frame(scene) { nxt.call }
end

PokeAccess::Hooks.before_hook("PokemonStarterSelection", :pressBall, :optional => true) do |scene, _args|
  PokeAccess::StarterSelection.shown(scene)
end

PokeAccess::Verbosity.define_reading(:pokemon_choice, :vb_pokemon_choice, :vbh_pokemon_choice, :pokemon)
