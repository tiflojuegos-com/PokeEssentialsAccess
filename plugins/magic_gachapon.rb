# Magic Gachapon (Kyu and Clara's GachaScene; royal, awakening, consonancia, perseida): @banner_sel picks the banner and
# @sel the button, read on refresh with the banner's name and featured rewards, its counters, each pull's reward and what
# is left after it.
module PokeAccess
  module MagicGachapon
    # Button labels as each copy's source writes them, before its _INTL, in cursor order: Royal's five (sprites
    # numbered 1, 2, 4, 5, 3), Consonancia's four (1, 2, 4, 3), Awakening's three; the copy is told by its highest
    # button sprite. The cursor's next place after the last button is the banner itself, where left and right change it.
    BUTTONS_FIVE  = ["Info.", "Tirar x1", "Tirar x10", "Ticket ULTRA", "Salir"]
    BUTTONS_FOUR  = ["Info.", "Tirar x1", "Tirar x10", "Salir"]
    BUTTONS_THREE = ["Información", "Tirar", "Salir"]

    # The folder of the character portraits a reveal shows, and the blank picture among them.
    PORTRAIT_DIR = /\Agachapj\z/i
    BLANK_PORTRAIT = /\Anada\z/i

    def self.buttons(scn)
      sprites = PokeAccess.ivar(scn, :@sprites)
      return BUTTONS_THREE unless sprites
      return BUTTONS_FIVE if sprites["button5"]
      sprites["button4"] ? BUTTONS_FOUR : BUTTONS_THREE
    end

    # A button's label as refresh paints it, through the game's _INTL (Royal's English build translates it).
    def self.button_label(text)
      (_INTL(text) rescue text).to_s
    end

    # The focused banner (by name and place in the strip, and the rewards it features, when it changed or when the
    # cursor moves up onto it), the focused button, and the counters beside the banner when they changed. The info key
    # repeats the featured rewards and the counters. Nothing while a pull's prizes are still to be followed (see settle).
    # param cut whether it cuts what is being said
    def self.refresh(scn, cut = true)
      sel  = PokeAccess.ivar(scn, :@sel)
      bsel = PokeAccess.ivar(scn, :@banner_sel)
      return if sel.nil? || scn.equal?(@revealed)
      banners = PokeAccess.ivar(scn, :@banners)
      counts = counters(scn, banners, bsel)
      banner = (banners.is_a?(Array) && bsel.is_a?(Integer)) ? banners[bsel] : nil
      feat = banner ? featured(banner) : nil
      PokeAccess::Info.set_info(:text, PokeAccess.sentences(counts.dup.unshift(feat)))
      banner_changed = PokeAccess::Cursor.changed?(scn, :gacha_banner, bsel)
      counts_changed = PokeAccess::Cursor.changed?(scn, :gacha_counts, counts)
      return unless PokeAccess::Cursor.changed?(scn, :gacha, [sel, bsel, counts])
      parts = []
      labels = buttons(scn)
      btn = labels[sel.to_i]
      on_banner = btn.nil? && sel.to_i == labels.length
      if (banner_changed || on_banner) && banner
        name = PokeAccess.clean((banner.name rescue "").to_s)
        parts.push(PokeAccess::Verbosity.list_entry(name, bsel + 1, banners.length)) unless name.empty?
        parts.push(feat) if feat
      end
      parts.push(button_label(btn)) if btn
      parts.concat(counts) if counts_changed
      PokeAccess.speak_clean(parts.join(". "), cut) unless parts.empty?
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The functions that make a pull or hand over a chosen prize, by copy: Royal's are the last two.
    PULLS = %w[gachaponRead realizar_tirada_banner elegir_recompensa_banner]

    # Runs a pull, the block; the games chain up to ten with no frame between them.
    def self.pull
      @pulling = @pulling.to_i + 1
      yield
    ensure
      @pulling -= 1
    end

    # Marks that a pull of this scene has shown a prize; nil forgets it.
    def self.revealed(scn); @revealed = scn; end

    # Once the last pull is over, the focused button again and the counters, queued behind the prize.
    def self.settle
      return if @revealed.nil? || @pulling.to_i > 0
      scn = @revealed
      @revealed = nil
      PokeAccess::Cursor.reset(scn, :gacha_counts)
      PokeAccess::Cursor.reset(scn, :gacha)
      refresh(scn, false)
    end

    # Back from a question or a refusal over the screen: the button under the cursor again, left to settle where a pull
    # has shown a prize.
    def self.asked(scn)
      return if @revealed || @pulling.to_i > 0
      PokeAccess::Cursor.reset(scn, :gacha)
      refresh(scn, false)
    end

    # The three rewards a banner features (a BannerReward each: its picture and its row of stars), named from the
    # pictures; nil when one of them has a picture that names nothing (Awakening's blank ones).
    def self.featured(banner)
      rewards = (banner.rewards rescue nil)
      stars = (banner.stars rescue nil)
      return nil unless rewards.is_a?(Array) && stars.is_a?(Array) && !rewards.empty?
      names = []
      rewards.each_with_index do |path, i|
        n = reward_name(path)
        return nil if n.nil?
        names.push(PokeAccess::I18n.t(:gacha_prize, :name => n, :n => stars[i].to_i))
      end
      PokeAccess::I18n.t(:gacha_featured, :list => names.join("; "))
    end

    # What a reward picture shows, by its folder and file: Graphics/Pokemon/Eggs/X an egg of that species, another
    # Graphics/Pokemon folder the species itself (a form's id included), Graphics/Items/X the item; else nil.
    def self.reward_name(path)
      dirs = path.to_s.tr("\\", "/").split("/")
      id = dirs.pop.to_s.sub(/\.png\z/i, "")
      return nil if id.empty?
      if dirs.include?("Items")
        (GameData::Item.try_get(id.to_sym).name rescue nil)
      elsif dirs.include?("Pokemon")
        sp = (GameData::Species.try_get(id.to_sym).name rescue nil)
        (sp && dirs.include?("Eggs")) ? PokeAccess::I18n.t(:gacha_egg, :name => sp) : sp
      end
    end

    # The counts painted beside the banner, each an "x N" by its icon: Awakening's copy the coins it
    # spends, Royal's the pulls made on the banner and the two kinds of ticket it holds.
    def self.counters(scn, banners, bsel)
      if buttons(scn).equal?(BUTTONS_FIVE)
        name = (banners[bsel].name rescue nil)
        [PokeAccess::I18n.t(:gacha_pulls, :n => ($PokemonGlobal.get_tiradas_banner(name) rescue 0).to_i),
         PokeAccess::I18n.t(:gacha_tickets, :n => ($bag.quantity(:TICKETGACHA) rescue 0).to_i),
         PokeAccess::I18n.t(:gacha_ultra, :n => ($bag.quantity(:TICKETGACHAULTRA) rescue 0).to_i)]
      else
        [PokeAccess::I18n.t(:gacha_coins, :n => ($PokemonGlobal.gachaCoins rescue 0).to_i)]
      end
    end

    # A reward as its picture shows it, with the tier its stars and colour give it.
    # param qty the amount of an item or a decoration, where the copy passes one
    def self.reward(name, stars, qty = nil)
      n = PokeAccess.clean(name.to_s)
      return if n.empty?
      key = (qty && qty.to_i > 1) ? :gacha_prize_qty : :gacha_prize
      PokeAccess.speak(PokeAccess::I18n.t(key, :name => n, :q => qty.to_i, :n => stars.to_i), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The tier alone of a reward the game names right after in its own message.
    def self.tier(stars)
      PokeAccess.speak(PokeAccess::I18n.t(:gacha_stars, :n => stars.to_i), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Marks that an item reward has just been said, so the reveal it runs next (rewardAnim) says nothing more.
    def self.reward_said; @reward_said = true; end

    # A reveal (rewardAnim): the character a portrait shows, which the game names nowhere else, and the tier when its
    # stars are painted (a copy passing none paints none); nothing after an item reward just said.
    def self.reveal(path, stars)
      said = @reward_said
      @reward_said = false
      return if said
      name = portrait_name(path)
      n = stars.to_i
      if name
        n > 0 ? reward(name, n) : PokeAccess.speak(name, true)
      elsif n > 0
        tier(n)
      end
    end

    # The character a portrait from the gacha's own folder shows, by its file name with its words apart
    # ("AlistairDesenmascarado", "Albora1"); nil for any other picture or the blank one.
    def self.portrait_name(path)
      dirs = path.to_s.tr("\\", "/").split("/")
      id = dirs.pop.to_s.sub(/\.png\z/i, "")
      return nil unless dirs.last.to_s =~ PORTRAIT_DIR
      return nil if id.empty? || id =~ BLANK_PORTRAIT
      id.gsub(/([a-z])([A-Z])/, '\\1 \\2').gsub(/([A-Z]+)([A-Z][a-z])/, '\\1 \\2').gsub(/([A-Za-z])(\d)/, '\\1 \\2')
    end

    # An item prize as the copy hands it over: Royal's carries an amount before the stars and is named by
    # its message afterwards, Awakening's goes into the bag in silence and is named here.
    def self.item_prize(args)
      args.length > 2 ? tier(args[-1]) : reward(item_name(args[0]), args[-1])
    end

    # An item prize's name. Awakening hands over the item's symbol (:HEALTHWING) on a gen-6 base, whose
    # table answers numbers only, so a symbol is looked up by name first.
    def self.item_name(id)
      id.is_a?(Symbol) ? (PokeAccess::Data.item_id(id) || [])[1] : PokeAccess::Data.item_name(id)
    end

    # The Info button's panel: the banner description, painted as a bitmap in its own loop, spoken as it opens.
    def self.info(scn)
      sel = PokeAccess.ivar(scn, :@banner_sel).to_i
      b = (PokeAccess.ivar(scn, :@banners) || [])[sel]
      d = (b.description rescue nil)
      PokeAccess.speak_clean(description(d.to_s), true)
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Back from the Info button's panel, which repaints nothing: the button under the cursor again.
    def self.info_closed(scn)
      PokeAccess::Cursor.reset(scn, :gacha)
      refresh(scn)
    end

    # A banner's description as it is said. A game whose copy marks it up in its own way rewrites it from its profile.
    def self.description(text)
      text
    end
  end
end

# On refresh, not update: GachaScene#update is the screen's blocking loop, so an after hook there runs only on exit.
PokeAccess::Hooks.after_hook("GachaScene", :refresh, :optional => true) { |s, _r, _a| PokeAccess::MagicGachapon.refresh(s) }
PokeAccess::Hooks.around_hook("GachaScene", :update, :optional => true) do |s, nxt, _a|
  PokeAccess::MenuReturn.over(lambda { PokeAccess::MagicGachapon.asked(s) }) { nxt.call }
end
PokeAccess::Hooks.after_hook("GachaScene", :dispose, :optional => true) do |_s, _r, _a|
  PokeAccess::MagicGachapon.revealed(nil)
  PokeAccess::Info.clear_text
end
PokeAccess::MagicGachapon::PULLS.each do |name|
  PokeAccess::Hooks.wrap_kernel(name, "plugin_gacha_#{name}", :around) do |_args, call_next|
    PokeAccess::MagicGachapon.pull { call_next.call }
  end
end
PokeAccess::Frame.each_pulse { PokeAccess::MagicGachapon.settle }
PokeAccess::Hooks.before_hook("GachaScene", :summaryWindow, :optional => true) { |s, _a| PokeAccess::MagicGachapon.info(s) }
PokeAccess::Hooks.after_hook("GachaScene", :summaryWindow, :optional => true, :hook_container => true) do |s, _r, _a|
  PokeAccess::MagicGachapon.info_closed(s)
end

# An item reward (Royal adds an amount before the stars): Awakening's goes into the bag unnamed, so it is named here,
# and the reveal it runs next says nothing more.
PokeAccess::Hooks.before_hook("GachaScene", :itemReward, :optional => true) do |_s, args|
  PokeAccess::MagicGachapon.item_prize(args)
  PokeAccess::MagicGachapon.reward_said
end
# The reveal every reward runs (a Pokemon, Royal's decorations, a banner's direct prize or character), picture first
# and stars second in every copy: its tier, the name left to the game's own message unless only the portrait shows it.
PokeAccess::Hooks.before_hook("GachaScene", :rewardAnim, :optional => true) do |s, args|
  PokeAccess::MagicGachapon.revealed(s)
  PokeAccess::MagicGachapon.reveal(args[0], args[1])
end
