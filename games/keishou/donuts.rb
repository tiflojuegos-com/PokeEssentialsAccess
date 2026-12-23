# The donuts of Keishou's markets (CraftDonut, 0382_DonutCrafting.rb): six berries make one, and the flavours of each berry,
# which only the colours of its bag icon show, decide which. The berry's row says them while a donut is being made.
module PokeAccess
  module KeishouDonuts
    # The berries by their main flavour and then by the second one, nil for a berry with that flavour alone.
    FLAVORS = {
      :fresh => { nil => [:POMEGBERRY], :bitter => [:BABIRIBERRY, :MICLEBERRY], :sour => [:KEBIABERRY],
                  :salty => [:LUMBERRY, :RINDOBERRY], :sweet => [:SALACBERRY, :STARFBERRY], :spicy => [:TANGABERRY] },
      :sour => { nil => [:KELPSYBERRY], :sweet => [:ASPEARBERRY], :fresh => [:CHARTIBERRY, :CHILANBERRY],
                 :bitter => [:JABOCABERRY, :SITRUSBERRY], :spicy => [:MARANGABERRY, :SHUCABERRY], :salty => [:WACANBERRY] },
      :spicy => { nil => [:QUALOTBERRY], :salty => [:CHERIBERRY], :sour => [:CHOPLEBERRY], :bitter => [:CUSTAPBERRY],
                  :sweet => [:HABANBERRY], :fresh => [:ROSELIBERRY] },
      :sweet => { nil => [:HONDEWBERRY], :fresh => [:CHESTOBERRY], :sour => [:COLBURBERRY, :PAYAPABERRY],
                  :spicy => [:ENIGMABERRY], :bitter => [:GANLONBERRY], :salty => [:KASIBBERRY] },
      :bitter => { nil => [:GREPABERRY], :salty => [:APICOTBERRY, :ORANBERRY], :fresh => [:COBABERRY, :PASSHOBERRY],
                   :sweet => [:RAWSTBERRY], :spicy => [:ROWAPBERRY], :sour => [:YACHEBERRY] },
      :salty => { nil => [:TAMATOBERRY], :bitter => [:KEEBERRY], :sour => [:LANSATBERRY, :PERSIMBERRY],
                  :fresh => [:LEPPABERRY], :sweet => [:LIECHIBERRY, :PECHABERRY], :spicy => [:OCCABERRY, :PETAYABERRY] }
    }
    WORDS = { :fresh => :ks_fl_fresh, :sour => :bdx_fl_sour, :spicy => :bdx_fl_spicy, :sweet => :bdx_fl_sweet,
              :bitter => :bdx_fl_bitter, :salty => :ks_fl_salty }
    @baking = false

    # Runs the donut maker (the block) with the berries' flavours on the bag's rows.
    def self.baking
      @baking = true
      yield
    ensure
      @baking = false
    end

    # A bag row's marks: a berry's flavours while a donut is being made, else none (Menus.bag_decorators).
    def self.marks(_bag, item)
      return [] unless @baking
      FLAVORS.each do |main, seconds|
        hit = seconds.find { |_second, berries| berries.include?(item) }
        return [line(main, hit[0])] if hit
      end
      []
    end

    # The words for a berry's flavours, as a text key with its fields.
    def self.line(main, second)
      word = PokeAccess::I18n.t(WORDS[main])
      return [:ks_berry_flavor, { :main => word }] if second.nil?
      [:ks_berry_flavors, { :main => word, :second => PokeAccess::I18n.t(WORDS[second]) }]
    end
  end
end

unless PokeAccess::Menus.bag_decorators.include?(PokeAccess::KeishouDonuts)
  PokeAccess::Menus.bag_decorators.push(PokeAccess::KeishouDonuts)
end

PokeAccess::Hooks.wrap_global("CraftDonut", "ks_donuts", :around) { |_args, nxt| PokeAccess::KeishouDonuts.baking { nxt.call } }
