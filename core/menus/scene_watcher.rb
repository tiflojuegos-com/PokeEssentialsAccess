module PokeAccess
  # For screens that run their own blocking input loop: holds the scene for the loop method's duration (an around
  # hook) and polls the reader each frame.
  module SceneWatcher
    # Wires a scene's blocking-loop method to a reader answering watch(scene), unwatch and poll: an around hook (none
    # where the class or method is absent) holds the scene while the method runs, and every frame polls the reader.
    # param opts :again => true calls the reader's again once each question or screen opened over the loop has closed
    # (MenuReturn.over); the rest go to the hook (a plugin reader passes :optional => true)
    def self.wire(cls, meth, reader, opts = {})
      again = opts[:again] ? lambda { reader.again } : nil
      PokeAccess::Game.define do
        around(cls, meth, opts.reject { |k, _v| k == :again }) do |scene, call_next, _a|
          reader.watch(scene)
          begin
            again ? PokeAccess::MenuReturn.over(again) { call_next.call } : call_next.call
          ensure
            reader.unwatch
          end
        end
        poll_each_frame { reader.poll }
      end
    end

    # wire for the common shape: the block gets the held scene and returns [key, text] (text may be callable), spoken
    # via Cursor.announce when key changes; a non-pair skips the frame. The first read after opening is queued.
    # param opts :queued => true to queue every read (a reader adding to another's line); :again => true says the entry
    # again, queued, after what was opened over it; the rest go to wire
    # return the holder, for readers needing extra hooks over the same state
    def self.reader(cls, meth, slot, opts = {}, &blk)
      queued = opts[:queued]
      holder = Object.new
      meta = class << holder; self; end
      meta.send(:define_method, :watch) do |scene|
        @scene = scene
        @opening = true
        PokeAccess::Cursor.reset(self, slot)
      end
      meta.send(:define_method, :unwatch) do
        @scene = nil
        PokeAccess::Cursor.reset(self, slot)
      end
      meta.send(:define_method, :again) { PokeAccess::Cursor.again(self, slot) }
      meta.send(:define_method, :poll) do
        s = @scene
        next unless s
        begin
          pair = blk.call(s)
          next unless pair.is_a?(Array)
          spoken = PokeAccess::Cursor.announce(self, slot, pair[0], !@opening && !queued) do
            t = pair[1]
            t.respond_to?(:call) ? t.call : t
          end
          @opening = false if spoken
        rescue StandardError => e
          PokeAccess.log_once("scene_watcher_#{slot}", e)
        end
      end
      wire(cls, meth, holder, opts.reject { |k, _v| k == :queued })
      holder
    end
  end
end
