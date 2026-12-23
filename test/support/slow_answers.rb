# Rooms of boulders (Puzzles::Boulders) whose answers come some frames after each push, as a search spread over them has it.
module SlowAnswers
  LATE = 6

  # Runs a block with answer(false) and fatal(false) nil for LATE frames from the first time a state is asked about.
  def slowly
    rooms = PokeAccess::Puzzles::Boulders
    since = {}
    [:answer, :fatal].each do |what|
      rooms.send(:alias_method, "at_once_#{what}", what)
      rooms.send(:define_method, what) do |now = true|
        next send("at_once_#{what}", now) if now
        next nil unless ready?
        asked = since[[object_id, what, instance_variable_get(:@state)]] ||= PokeAccess::World::Epoch.frame
        PokeAccess::World::Epoch.frame - asked < LATE ? nil : send("at_once_#{what}", now)
      end
    end
    yield
  ensure
    [:answer, :fatal].each do |what|
      rooms.send(:alias_method, what, "at_once_#{what}")
      rooms.send(:remove_method, "at_once_#{what}")
    end
  end
end
