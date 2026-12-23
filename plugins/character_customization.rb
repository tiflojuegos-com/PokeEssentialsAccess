module PokeAccess
  # shiney570's Character Customization (CharacterCustomizationScene): the body parts on the left and the clothes of the
  # focused one on the right, both read as command lists. Its one loop updates only the list in use, so a list taken up
  # again on the row it was left on is said here, and so is a garment put on, which only the figure shows.
  module CharacterCustomization
    @scene = nil

    def self.hold(scene); @scene = scene; end
    def self.release; @scene = nil; end

    # The list the keys move now.
    def self.list(scene)
      PokeAccess.ivar(scene, :@firstSelection) ? PokeAccess.sprite(scene, "cmdwindow") : PokeAccess.ivar(scene, :@cmdwindow2)
    end

    # From the frame poller: the focused row, once the keys pass from one list to the other.
    def self.poll
      return unless @scene
      opening = PokeAccess::Cursor.pending?(@scene, :charcustom_side)
      return unless PokeAccess::Cursor.changed?(@scene, :charcustom_side, PokeAccess.ivar(@scene, :@firstSelection)) && !opening
      win = list(@scene)
      PokeAccess.speak(PokeAccess::Menus.focused_text(win), true)
      PokeAccess::Menus.mark_read(win)
    end

    # Back from the question that leaves the screen: the focused row again.
    def self.again
      PokeAccess::Menus.list_again(list(@scene)) if @scene
    end

    # Says the focused garment as worn.
    def self.dressed(scene)
      item = PokeAccess.ivar(scene, :@list)[PokeAccess.ivar(scene, :@cmdwindow2).index]
      PokeAccess.speak_clean("#{item}, #{PokeAccess::I18n.t(:wardrobe_worn)}", true)
    end
  end
end

PokeAccess::Hooks.around_hook("CharacterCustomizationScene", :update, :optional => true) do |scene, nxt, _a|
  PokeAccess::CharacterCustomization.hold(scene)
  begin
    PokeAccess::MenuReturn.over(lambda { PokeAccess::CharacterCustomization.again }) { nxt.call }
  ensure
    PokeAccess::CharacterCustomization.release
  end
end
PokeAccess::Hooks.after_hook("CharacterCustomizationScene", :changeClothes, :optional => true) do |scene, _r, _a|
  PokeAccess::CharacterCustomization.dressed(scene)
end
PokeAccess::Frame.each_pulse { PokeAccess::CharacterCustomization.poll }
