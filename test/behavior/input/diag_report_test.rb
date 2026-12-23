# What the diagnostics report previews of a screen's instance variables: never the value of one that holds a password,
# since the report is a file players send.
class DiagReportTest < PokeAccessTest
  # The online screen of Reborn, Insurgence, Zeta and Omicron, as it stands with what the player typed.
  class Connect
    def initialize
      @username = "Ana"
      @password = "s3creto"
      @oldPassword = "s3creto2"
      @state = 2
      @pass = "s3creto3"
      @passages = 7
    end
  end

  test "a password typed on the open screen stays out of the report, the rest is previewed" do
    said = PokeAccess::Keys.ivar_preview(Connect.new)
    assert_equal ["@oldPassword=(hidden)", "@pass=(hidden)", "@passages=7", "@password=(hidden)",
                  "@state=2", "@username=\"Ana\""], said
  end
end
