# The names Fire Ash's and Platinum Dawn's editor gave once and that hold for one page or one copy alone: a townsperson
# standing where another page of the event shows a character, a sailor where another page fought a gentleman, the count kept
# after a machine of the Game Corner and the berry trees that hand their berry over as the hidden items do.
module PokeAccess
  module FireAshStandIns
    # The numbered sheets of the townsfolk of no name ("NPC 01" to "NPC 28").
    CROWD = 1..28
    CROWD_SHEET = /\ANPC 0*(\d+)\z/
    # A Game Corner's machine or its attendant, before the number of its copy.
    COUNTED = /\A((?:slot|vending) machine|voltorb flip(?: man)?)\s+\d+\z/i
    BERRY_TREE = /\Aberrytree/i

    # An editor name as it holds for the event's live page: empty for a stand-in (stand_in?), a machine's without the
    # number of its copy.
    def self.own_name(name, ev)
      return name if name.empty? || PokeAccess::Locator.trainer_named?(name)
      return $1 if name =~ COUNTED
      stand_in?(ev, name) ? "" : name
    end

    # Whether the live page of an event shows someone of the crowd where another of its pages shows a character: the gym's
    # guide once Ash has gone; one whose own line says the event's name is that character.
    def self.stand_in?(ev, name)
      return false unless crowd?(ev.character_name.to_s) && elsewhere_character?(ev)
      PokeAccess::Locator.text_speaker(ev).to_s.downcase != name.downcase
    end

    # Whether a sheet is one of the crowd's.
    def self.crowd?(sheet)
      number = sheet[CROWD_SHEET, 1]
      number && CROWD.include?(number.to_i) ? true : false
    end

    # Whether some page of an event wears a person's sheet that is not the crowd's.
    def self.elsewhere_character?(ev)
      pages = (PokeAccess.ivar(ev, :@event).pages rescue nil)
      Array(pages).any? do |page|
        sheet = (page.graphic.character_name rescue nil).to_s
        sheet =~ PokeAccess::Locator::CHARACTER_SHEET_RE && !crowd?(sheet)
      end
    end

    # A berry tree's name with the berry it draws, or nil for any other sheet.
    def self.berry_tree(ev)
      return nil unless ev.character_name.to_s =~ BERRY_TREE
      PokeAccess::Berry.label(ev)
    end
  end
end

PokeAccess::Game.define("fireash_common") do
  override("PokeAccess::Locator", :own_name) do |_mod, original, args|
    PokeAccess::FireAshStandIns.own_name(original.call, args[0])
  end

  event_name { |ev| PokeAccess::FireAshStandIns.berry_tree(ev) }
  name_event(lambda { |ev| PokeAccess::FireAshNaming.sheet_person(ev.character_name.to_s) },
             :map => 312, :event => 2, :sprite => "trchar027")
end
