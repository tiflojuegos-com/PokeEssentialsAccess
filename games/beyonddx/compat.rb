# Pokemon Beyond DX on mkxp-z: mkxp.json's preloadScript runs this file before the game's scripts and the mod's loader,
# to neutralize what the game loads for its RPG Maker XP player and mkxp-z cannot run:
# - RGSS Linker (0183_RGSS Linker.rb) raises LoadError: its guard, Kernel's @RGSS_Linker, is set first.
# - FmodEx (0184_Audio module.rb) needs RGSS Linker: its guard, Audio's @bgm_play, is set with the natives the game
#   would save. The guard skips the whole block, its own play functions included, and they only scaled by volumes
#   fixed at 100, so mkxp-z's natives play as the game's would.
module BeyondDxCompat
  # Every Audio function the game's FmodEx block saves before replacing it.
  NATIVES = [:bgm_play, :bgm_fade, :bgm_stop, :bgs_play, :bgs_fade, :bgs_stop, :me_play, :me_fade, :me_stop,
           :se_play, :se_stop]

  # Sets RGSS Linker's guard, so its script never loads the DLL.
  def self.skip_linker
    Kernel.instance_variable_set(:@RGSS_Linker, {}) unless Kernel.instance_variable_get(:@RGSS_Linker)
  end

  # Sets FmodEx's guard with the natives saved; once only, since an F12 reset runs this file again.
  def self.skip_fmodex
    Object.const_set(:FmodEx, Module.new) unless Object.const_defined?(:FmodEx)
    return if Audio.instance_variable_get(:@bgm_play)
    NATIVES.each { |m| Audio.instance_variable_set("@#{m}", Audio.method(m)) }
  end

  # Runs every neutralization; a failure is written to accessibility/compat_error.txt.
  def self.apply
    skip_linker
    skip_fmodex
  rescue StandardError => e
    begin
      Dir.mkdir("accessibility") unless File.directory?("accessibility")
      File.open("accessibility/compat_error.txt", "w") do |f|
        f.write(([e.class.to_s + ": " + e.message.to_s] + (e.backtrace || [])[0, 5]).join("\n") + "\n")
      end
    rescue StandardError
      nil
    end
  end
end

BeyondDxCompat.apply
