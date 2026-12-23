# A dictionary whose file cannot be written, as one marked read-only, and what is said of a change to it.
module ReadOnlyStore
  # Runs the block with the store's file, as it stands, read-only.
  def self.with(store)
    store.save
    File.chmod(0444, store::FILE)
    yield
  ensure
    File.chmod(0644, store::FILE) if File.exist?(store::FILE)
  end

  # The line that a change could not be saved in the store's file.
  def self.line(store)
    PokeAccess::I18n.t(:dict_not_saved, :file => File.basename(store::FILE))
  end
end
