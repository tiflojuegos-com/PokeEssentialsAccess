# This Gym of Mine's names for the locator where its maps' editor names and sheets would speak: the people its own
# dialogue names, the challengers by the name they give, the clerks and goons its editor calls "Mart", "RR1" or "Goon_2",
# the construction plots (empty, with their builder, or with a building of each look), the Intro room's gym type choices,
# the house door while it lets no one in, the bed and the mailbox, and a girl whose sheet's trainer class the game has
# given to the Rider gang; the Intro's debug quick start is left out.
module PokeAccess
  module TgomNaming
    # A goon of the Rider gang named by its editor code ("RR3", "Goon_2"); the game calls them Goon.
    GOON_CODE = /\A(?:RR|Goon_)\d+\z/
    # A trainer's numbered sheet, whose class says who wears it wrong: the game gave some of the numbers to other classes and
    # draws a Bird Keeper as a Juggler.
    TRAINER_SHEET = /\Atrchar\d+\z/
    # The Intro room's question on a gym type, capturing the type as painted.
    TYPE_CHOICE = /\ADo you chose ([A-Za-z]+)\?/
    # What a plot's builder says while no building stands there (maps 4 and 32).
    EMPTY_PLOT = /\AA new building is set to be constructed here/
    # A plot's building by its sheet: the three looks the plans give, named as the census clerk calls them.
    BUILDINGS = {
      "BuildingNormal" => :tgom_building_regular,
      "BuildingNeo" => :tgom_building_neo,
      "BuildingEyeCatching" => :tgom_building_quirky
    }

    # True for a shop clerk the editor named "Mart".
    def self.mart_clerk?(ev)
      PokeAccess::Locator.own_name(ev) == "Mart" && PokeAccess::Locator.shop_event?(ev)
    end

    # True for a Rider gang goon named by its editor code.
    def self.goon_code?(ev)
      PokeAccess::Locator.own_name(ev) =~ GOON_CODE ? true : false
    end

    # The name someone on a trainer's sheet (TRAINER_SHEET) opens their line with where the editor gave them none, or nil.
    def self.challenger(ev)
      loc = PokeAccess::Locator
      return nil unless ev.character_name.to_s =~ TRAINER_SHEET && loc.placeholder_name?(loc.own_name(ev))
      loc.text_speaker(ev)
    end

    # True for the builder standing on a plot with no building yet.
    def self.empty_plot?(ev)
      PokeAccess::Locator.live_text(ev) =~ EMPTY_PLOT ? true : false
    end

    # The gym type a choice of the Intro room asks about ("Fire type"), or nil.
    def self.type_choice(ev)
      m = TYPE_CHOICE.match(PokeAccess::Locator.live_text(ev))
      m ? PokeAccess::I18n.t(:tgom_type_choice, :type => m[1]) : nil
    end

    # The Icy Rock of Map 91's ball, whose quest page also talks, named as any ball's item while items are named;
    # nil otherwise, leaving it to the core.
    def self.quest_item_name
      return nil unless PokeAccess::Config.name_items
      PokeAccess::I18n.t(:loc_object_named, :name => PokeAccess::Data.item_name(:ICYROCK))
    end

    # True for a door page the player works that takes no one anywhere (the house before the game gives it).
    def self.shut?(ev)
      PokeAccess.ivar_i(ev, :@trigger) <= 2 && !PokeAccess::Locator.transfers?(ev)
    end

    # True for the Intro map's debug quick start, which names the player Red and skips the registration.
    def self.quick_start?(ev)
      ($game_map.map_id rescue nil) == 1 && PokeAccess::Locator.own_name(ev) == "Quick start intro"
    end
  end
end

PokeAccess::Game.define("thisgymofmine") do
  stock_crowd
  name_event("Desiree", :map => 32, :event => 34, :sprite => "trchar007")
  name_event("Jacob", :map => 32, :event => 35, :sprite => "NPC 19")
  name_event("Liz", :map => 32, :event => 36, :sprite => "NPC 26")
  name_event("Amanda", :map => 31, :event => 2, :sprite => "trchar023")
  name_event("Shane", :map => 45, :event => 1, :editor => "Dev")
  name_event("Lillith", :map => 77, :event => 1, :sprite => "NPC 04")
  name_event("Mr. Fish", :map => 88, :event => 1, :sprite => "NPC 12")
  name_event(:loc_look_girl, :map => 16, :event => 3, :sprite => "trchar032")
  name_event("Rare Candy Man", :sprite => "NPC 07", :editor => "Mart")
  name_event(:loc_person, :map => 81, :event => 14, :sprite => "phone009")
  name_event(lambda { PokeAccess::TgomNaming.quest_item_name }, :map => 91, :event => 5, :sprite => "Object ball")
  name_event(lambda { PokeAccess::Data.species_name(:PIKACHU) }, :map => 46, :event => 8, :sprite => "Pokemon 01")
  name_event(lambda { PokeAccess::Data.species_name(:NIDORANmA) }, :map => 46, :event => 9, :sprite => "Pokemon 04")
  name_event(lambda { |ev| PokeAccess::Locator.trainer_name(ev) }, :map => 95, :event => 4, :editor => "Other")
  PokeAccess::TgomNaming::BUILDINGS.each { |sheet, label| name_event(label, :sprite => sheet, :category => :objects) }
  name_event(:tgom_plot, :sprite => "trchar014", :category => :objects,
             :when => lambda { |ev| PokeAccess::TgomNaming.empty_plot?(ev) })
  name_event(lambda { |ev| PokeAccess::TgomNaming.type_choice(ev) }, :map => 1, :event => 3..38)
  name_event(:loc_sign_locked, :map => 32, :event => 8, :editor => "Home door",
             :when => lambda { |ev| PokeAccess::TgomNaming.shut?(ev) })
  name_event(:tgom_bed, :map => 43, :event => 12)
  name_event(lambda { |ev| PokeAccess::Locator.taken_to(ev, PokeAccess::I18n.t(:tgom_mailbox)) },
             :map => 32, :event => 27)
  event_name { |ev| PokeAccess::TgomNaming.mart_clerk?(ev) ? PokeAccess::I18n.t(:loc_shopkeeper) : nil }
  event_name { |ev| PokeAccess::TgomNaming.goon_code?(ev) ? "Goon" : nil }
  event_name { |ev| PokeAccess::TgomNaming.challenger(ev) }
  event_hidden { |ev| PokeAccess::TgomNaming.quick_start?(ev) }
end
