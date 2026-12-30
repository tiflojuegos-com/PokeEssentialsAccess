module PokeAccess
  # Number choosers: a quantity text window (starting with "x" or v22's "×", which keeps it apart from dialogue) is
  # read on change with its price, and the digit-column entry by column.
  module NumberEntry
    # LAYOUT: the alignment and break tags, turned into spaces; the first one of a quantity line parts its amount from
    # its price. AMOUNT: "x" or "×" and the amount. PRICE: a figure with its separators, "$" before it or a unit after,
    # in as many words as the shop paints ("$ 600", "100 PB", "2.5 Coronas").
    LAYOUT = /<\s*\/?\s*(?:r|br)\s*\/?\s*>/i
    AMOUNT = /\A(?:x|\303\227)\s*(\d+)\s*\z/
    PRICE = /\A\$?\s*(\d[\d.,]*)\s*(.*)\z/

    # Drops the module-wide last amount, so reopening a prompt on the same amount speaks again.
    def self.forget; @last = nil; end

    # A line the prompt shows beside its amount (the mart's count in the bag), said once, queued, after the next
    # amount; nil drops it.
    def self.aside=(t); @aside = t; end

    # UIHelper opens a quantity window over a party or storage row. Restore that row on every way out.
    def self.with_prompt(question)
      previous = @question
      @question = question
      PokeAccess::Info.while_shown(question) { yield }
    ensure
      @question = previous
    end

    # A quantity line as it is said, its amount and the price beside it, or nil for any other text.
    def self.line(raw)
      amount, price = raw.to_s.split(LAYOUT, 2)
      return nil unless PokeAccess.clean(amount.to_s) =~ AMOUNT
      n = $1.to_i.to_s
      cost = price_text(PokeAccess.clean(price.to_s.gsub(LAYOUT, " ")))
      cost.empty? ? n : "#{n}, #{cost}"
    end

    # A price as said: a figure alone or with "$" in the game's money, one with a unit with that unit, its thousands
    # unparted; a price in words ("Free") as painted.
    def self.price_text(t)
      return t unless t =~ PRICE
      figure, unit = $1, $2
      figure = figure.gsub(/[.,](?=\d{3}(?!\d))/, "")
      return "#{figure} #{unit}" unless unit.empty?
      PokeAccess::I18n.t(PokeAccess::Config.money_label, :n => figure.to_i)
    end

    # Speaks a quantity line, deduped on [window, line] (every prompt builds a fresh window), the first amount of a
    # window queued behind its question and the next ones interrupting, then the aside the prompt left; the window
    # itself is held, since 1.8.7 recycles object ids.
    def self.on_text(win, raw)
      msg = line(raw)
      return if msg.nil?
      if @question
        prompt = PokeAccess.sentences([@question, msg])
        PokeAccess::Info.set_info(:text, prompt, prompt)
      end
      same = @last && @last[0].equal?(win)
      return if same && @last[1] == msg
      @last = [win, msg]
      PokeAccess::Shops.prompt_amount(msg) if defined?(PokeAccess::Shops)
      PokeAccess.speak(msg, same ? true : false)
      return unless @aside
      PokeAccess.speak(@aside, false)
      @aside = nil
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # Place value (power of ten, 0 = units) => its spoken column name.
    PLACES = [:ne_units, :ne_tens, :ne_hundreds, :ne_thousands, :ne_tenk, :ne_hundredk, :ne_millions]

    # Whether a number is being entered digit by digit.
    def self.digit_prompt?; !@digit_prompt.nil?; end

    # Whether an event is waiting for a button.
    def self.button_prompt?; @button_prompt ? true : false; end

    # Runs an event's wait for any button (command 105), which shows nothing: both keys say it, and it is said behind
    # what is being said, but once for a wait its event comes round to again (a picture the arrows turn).
    # param index the command's place in its event
    def self.with_button(index)
      previous = @button_prompt
      @button_prompt = true
      line = PokeAccess::I18n.t(:ne_button_wait)
      wait = [PokeAccess::Pathfinder.event_ends, index]
      PokeAccess.speak(line, false) unless wait == @button_wait
      @button_wait = wait
      PokeAccess::Info.while_shown(line) { yield }
    ensure
      @button_prompt = previous
    end

    # Runs a number entry by digits (pbChooseNumber): T says the question open and the number, and Ctrl+T the column too.
    # An event's own entry (command 103) opens over no message, with the number alone.
    def self.with_digits
      previous = @digit_prompt
      @digit_prompt = PokeAccess::Info.shown_line || ""
      PokeAccess::Info.kept { yield }
    ensure
      @digit_prompt = previous
    end

    # The spoken name of a digit column by its power of ten.
    def self.place_name(pw)
      PLACES[pw] ? PokeAccess::I18n.t(PLACES[pw]) : PokeAccess::I18n.t(:ne_place, :n => (10 ** pw))
    end

    # Reads a digit-column number entry (Window_InputNumberPokemon): the total on open, queued behind its question,
    # the column and its digit ("hundreds: 0") when the cursor moves, the new total when the number changes.
    def self.on_digit_window(win)
      idx = win.instance_variable_get(:@index)
      num = (win.number rescue nil)
      return if idx.nil? || num.nil?
      li = win.instance_variable_get(:@access_lastidx)
      ln = win.instance_variable_get(:@access_lastnum)
      win.instance_variable_set(:@access_lastidx, idx)
      win.instance_variable_set(:@access_lastnum, num)
      if @digit_prompt && (idx != li || num != ln)
        line = PokeAccess.sentences([@digit_prompt, num.to_s])
        row = PokeAccess.sentences([line, digit_column_text(win)])
        PokeAccess::Info.set_info(:message, line, row)
      end
      if li.nil?
        PokeAccess.speak(num.to_s, false)
      elsif idx != li
        PokeAccess.speak(digit_column_text(win), true)
      elsif num != ln
        PokeAccess.speak(num.to_s, true)
      end
    rescue StandardError => e
      PokeAccess.swallowed(e)
      nil
    end

    # The spoken "<column>: <digit>" for the cursor's slot, or the sign slot ("sign: plus/minus") when
    # the entry is signed and the cursor sits on it.
    def self.digit_column_text(win)
      dmax = win.instance_variable_get(:@digits_max).to_i
      sign = (win.sign rescue false)
      idx  = win.instance_variable_get(:@index).to_i
      digits = dmax + (sign ? 1 : 0)
      if sign && idx == 0
        neg = win.instance_variable_get(:@negative)
        return "#{PokeAccess::I18n.t(:ne_sign)}: #{PokeAccess::I18n.t(neg ? :ne_minus : :ne_plus)}"
      end
      pw = digits - 1 - idx
      digit = ((win.number rescue 0).abs / (10 ** pw)) % 10
      "#{place_name(pw)}: #{digit}"
    end
  end
end

["Window_UnformattedTextPokemon", "Window_AdvancedTextPokemon"].each do |cn|
  PokeAccess::Hooks.after_hook(cn, :text=) do |w, _r, args|
    PokeAccess::NumberEntry.on_text(w, args[0])
  end
end

PokeAccess::Hooks.around_hook("Interpreter", :command_105, :optional => true, :hook_container => true) do |i, nxt, _args|
  PokeAccess::NumberEntry.with_button(PokeAccess.ivar(i, :@index)) { nxt.call }
end

PokeAccess::Hooks.wrap_kernel("pbChooseNumber", "digit_entry_info", :around) do |_args, nxt|
  PokeAccess::NumberEntry.with_digits { nxt.call }
end

# The digit-column quantity selector draws its digits to a bitmap: read while active.
PokeAccess::Hooks.after_hook("Window_InputNumberPokemon", :update) do |win, _r, _a|
  PokeAccess::NumberEntry.on_digit_window(win) if (win.active rescue false)
end

# A new selector starts a new prompt: forget the amount spoken last.
PokeAccess::Hooks.after_hook("Window_InputNumberPokemon", :initialize) do |_w, _r, _a|
  PokeAccess::NumberEntry.forget
end
