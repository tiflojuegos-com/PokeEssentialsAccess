# Destiny Tower's events as the screen shows them: an item sprite by the class it draws (Create events.rb copies the
# templates as <template>_copy<id>_<suffix>), a Pokemon or whoever guards a boss floor by its sprite, the stairs, an
# exit, only once the minimap has them, and the "?" bubble of Event Indicators over whoever carries it.
module PokeAccess
  module RelictTower
    # The copies createPokemonEventsDungeon lays on a floor: template and suffix (item symbol, GOLD_<n>, species).
    COPY = /\A(item|gold|dialogue_poke)_copy\d+_(.+)\z/

    # The item sprites, by the word for the class each one draws.
    ITEM_SPRITES = { "item_ball" => :rel_item_ball, "item_tm" => :rel_item_tm, "item_berry" => :rel_item_berry,
                     "item_potion" => :rel_item_potion, "item_usual" => :loc_object, "item_gold" => :rel_item_gold }

    # The empty map ("Refresh") every change of floor passes through.
    PASSAGE_MAP = 4

    # Arceus and the lake trio, by the event names that open with theirs (arcy_respite, arcyTutorial).
    HOSTS = { "arcy" => :ARCEUS, "azelf" => :AZELF, "mesprit" => :MESPRIT, "uxie" => :UXIE }
    HOST = /\A(arcy|azelf|mesprit|uxie)(?![a-z])/

    # A boss floor's guard: the event the game dresses as it arrives, and the sheet of a Gym Leader or a Champion.
    BOSS = "bossEvent"
    RIVAL_SHEET = /\Atrainer_(?:LEADER|CHAMPION)_(\w+)\z/

    # The name of an event these rules cover, or nil to leave it to the core; a copy already picked up (its sprite
    # cleared) keeps its class, so its internal name is never said.
    def self.event_name(ev)
      return PokeAccess::I18n.t(:rel_stairs) if stairs?(ev)
      return boss_name(ev) if ev.name.to_s == BOSS
      host = HOST.match(ev.name.to_s)
      return species(HOSTS[host[1]].to_s) if host
      m = COPY.match(ev.name.to_s)
      return species(m[2]) || PokeAccess::Util.capitalized(m[2].split("_")[0]) if m && m[1] == "dialogue_poke"
      key = ITEM_SPRITES[ev.character_name.to_s] || (m && (m[1] == "gold" ? :rel_item_gold : :loc_object))
      return nil unless key
      it = (m && m[1] == "item") ? item(m[2]) : nil
      it ? PokeAccess::I18n.t(:loc_object_named, :name => it) : PokeAccess::I18n.t(key)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The item a floor copy gives, by the symbol its name ends in, while name_items is on; else nil.
    def self.item(sym)
      return nil unless (PokeAccess::Config.name_items rescue true)
      _id, nm = PokeAccess::Data.item_id(sym.upcase)
      (nm && !nm.to_s.empty?) ? nm.to_s : nil
    end

    # A dialogue Pokemon's species name, from the symbol its name ends in (a form's too: SLOWKING_1).
    def self.species(sym)
      nm = PokeAccess::Data.species_name(sym.to_sym)
      (nm && !nm.to_s.strip.empty?) ? nm.to_s : nil
    end

    # Who guards a boss floor, by the sprite prepareBattleBoss gives it: a trainer's class and name, as its battle
    # writes them, or a wild Pokemon's species, with the shiny word when it is drawn in another hue, as shinies are.
    def self.boss_name(ev)
      sheet = ev.character_name.to_s
      rival = RIVAL_SHEET.match(sheet)
      return [PokeAccess::Locator.sprite_trainer_class(sheet), _INTL(rival[1]).tr("_", " ")].compact.join(" ") if rival
      name = PokeAccess::Locator.sprite_species_named(sheet)
      return name if name.nil? || (ev.character_hue rescue 0).to_i == 0
      "#{name}, #{PokeAccess::Party.shiny_word(nil)}"
    end

    # True for a floor's stairs, by the name the game itself looks for.
    def self.stairs?(ev)
      (ev.name.to_s rescue "").include?("stairs")
    end

    # True for an event drawn with an item sprite, an object whatever it runs.
    def self.item?(ev)
      ITEM_SPRITES.key?((ev.character_name.to_s rescue ""))
    end

    # True for the stairs of a floor whose minimap has not shown them yet (DungeonLayoutCreate.rb: sawStairs unset). The
    # game forgets them as each battle ends; once shown, they stay known while the floor lasts.
    def self.unseen_stairs?(ev)
      return false unless stairs?(ev)
      return false unless ($game_map.metadata.has_flag?("dungeonDisplay") rescue false)
      !($PokemonGlobal.sawStairs rescue true) && @seen_on != floor_key
    end

    # The floor being walked: its map object, made anew for each floor, and its number.
    def self.floor_key
      [$game_map.__id__, ($PokemonGlobal.dungeonFloor rescue nil)]
    end

    # The minimap redrew its icons: a new floor forgets the last one's stairs, and the first time its own are shown
    # keeps them known and leaves them to be said (say_stairs).
    def self.minimap_drawn
      @seen_on = nil unless @seen_on == floor_key
      return if @seen_on || !($PokemonGlobal.sawStairs rescue false)
      @seen_on = floor_key
      @stairs_due = true
    end

    # Says that the stairs have come into view, once the floor's own name is out.
    def self.say_stairs
      return unless @stairs_due && PokeAccess::Control.free?
      @stairs_due = false
      PokeAccess.speak(PokeAccess::I18n.t(:rel_stairs_seen), false) if @seen_on == floor_key
    end

    # True while Event Indicators draws its bubble over the event (EventIndicator#visible, set on every update); a
    # target that is no map event never has one.
    def self.indicator?(ev)
      id = PokeAccess::Locator.event_id_of(ev)
      return false if id.nil?
      list = ($scene.spriteset.event_indicator_sprites rescue nil)
      sp = list.is_a?(Array) ? list[id] : nil
      return false if sp.nil? || (sp.disposed? rescue true)
      (sp.visible rescue false) ? true : false
    rescue StandardError => e
      PokeAccess.swallowed(e)
      false
    end
  end
end

PokeAccess::Game.define("relict") do
  event_name { |ev| PokeAccess::RelictTower.event_name(ev) }
  name_mark { |ev| PokeAccess::RelictTower.indicator?(ev) ? PokeAccess::I18n.t(:rel_indicator) : nil }
  event_category(:objects) { |ev| PokeAccess::RelictTower.item?(ev) }
  event_hidden { |ev| PokeAccess::RelictTower.unseen_stairs?(ev) }
  # The stairs lead on through a common event the core cannot follow: an exit to the locator, and one the routes that
  # go elsewhere keep off.
  override("PokeAccess::Locator", :transfers?) do |_mod, original, args|
    PokeAccess::RelictTower.stairs?(args[0]) || original.call
  end
  PokeAccess::Routes::Effects.touch_source { |ev| PokeAccess::RelictTower.stairs?(ev) ? [:exit] : nil }
  kernel("refreshEventsDungeonLayout", :after) { |_a, _r| PokeAccess::RelictTower.minimap_drawn }
  poll_each_frame { PokeAccess::RelictTower.say_stairs }
  # The empty map each floor change passes through under a black screen is no place to announce.
  override("PokeAccess::Locator", :map_name) do |_mod, original, args|
    args[0] == PokeAccess::RelictTower::PASSAGE_MAP ? nil : original.call
  end
end
