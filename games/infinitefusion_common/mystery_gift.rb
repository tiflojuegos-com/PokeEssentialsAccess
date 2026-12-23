module PokeAccess
  # The Mystery Gift of the title screen, in both games: the gift chosen from the list, whose row is only the name its
  # sender gave it, comes down as a picture (a Pokemon, an item or a hat) that no text names. It is said, queued, as the
  # list closes on it.
  module IFMysteryGift
    # Runs one download for trainer, whose list of gifts loaded gives.
    def self.downloading(trainer)
      @trainer = trainer
      yield
    ensure
      @trainer = nil
      @gifts = nil
    end

    # Keeps the gifts the file brought, [id, quantity, content, name] each.
    def self.loaded(gifts)
      @gifts = gifts if @trainer && gifts.is_a?(Array)
    end

    # Says the picture of the gift at index of the list the game shows, the ones not received before.
    def self.chosen(index)
      return if @gifts.nil? || !index.is_a?(Integer) || index < 0
      got = @trainer.mystery_gifts.map { |g| g[0] }
      gift = @gifts.reject { |g| got.include?(g[0]) }[index]
      t = gift ? picture(gift[2]) : nil
      PokeAccess.speak(t, false) unless t.nil? || t.empty? || t.casecmp(gift[3].to_s) == 0
    end

    # What a gift's picture shows, or nil.
    def self.picture(content)
      if content.is_a?(Symbol)
        PokeAccess::Data.item_name(content).to_s
      elsif content.respond_to?(:species)
        return PokeAccess::I18n.t(:hof_egg) if (content.egg? rescue false)
        [PokeAccess::Data.species_name(content.species).to_s].concat(PokeAccess::HallOfFame.sprite_marks(content)).join(", ")
      elsif content.respond_to?(:id)
        name = (get_hat_by_id(content.id).name rescue nil).to_s
        PokeAccess::I18n.t(:if_gift_hat, :name => name.empty? ? content.id.to_s.tr("_", " ") : name)
      end
    end
  end
end

PokeAccess::Game.define("infinitefusion_common") do
  kernel("downloadMysteryGifts", :around) do |args, nxt|
    PokeAccess::IFMysteryGift.downloading(args[3]) { nxt.call }
  end
  kernel("pbMysteryGiftReadFromJson", :after) { |_a, gifts| PokeAccess::IFMysteryGift.loaded(gifts) }
  kernel("pbShowCommands", :after) { |_a, index| PokeAccess::IFMysteryGift.chosen(index) }
end
