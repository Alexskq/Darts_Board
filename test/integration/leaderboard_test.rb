require "test_helper"

class LeaderboardTest < ActionDispatch::IntegrationTest
  MODERN_HEADERS = {
    "HTTP_USER_AGENT" => "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36"
  }.freeze

  test "orders leaderboard by points desc, wins desc, then name asc" do
    alice = Player.create!(name: "Alice")
    bob = Player.create!(name: "Bob")
    charlie = Player.create!(name: "Charlie")

    Matches::CreateFromRanking.call(ordered_player_ids: [ bob.id, alice.id, charlie.id ], played_on: Date.new(2026, 2, 24))
    Matches::CreateFromRanking.call(ordered_player_ids: [ alice.id, bob.id, charlie.id ], played_on: Date.new(2026, 2, 25))

    charlie.update!(active: false)

    get root_path, headers: MODERN_HEADERS
    assert_response :success

    assert_select "tbody tr", 2
    assert_select "tbody tr:nth-child(1) td:nth-child(2)", text: "Alice"
    assert_select "tbody tr:nth-child(2) td:nth-child(2)", text: "Bob"
    assert_select "tbody td", text: "Charlie", count: 0
  end

  test "deleting a match updates leaderboard totals immediately" do
    alpha = Player.create!(name: "Alpha")
    beta = Player.create!(name: "Beta")

    first_match = Matches::CreateFromRanking.call(ordered_player_ids: [ alpha.id, beta.id ], played_on: Date.new(2026, 2, 24))
    Matches::CreateFromRanking.call(ordered_player_ids: [ beta.id, alpha.id ], played_on: Date.new(2026, 2, 25))

    assert_difference("Match.count", -1) do
      assert_difference("MatchResult.count", -2) do
        delete match_path(first_match), headers: MODERN_HEADERS
      end
    end
    assert_redirected_to matches_path

    get root_path, headers: MODERN_HEADERS
    assert_response :success

    assert_select "tbody tr:nth-child(1) td:nth-child(2)", text: "Beta"
    assert_select "tbody tr:nth-child(1) td:nth-child(3)", text: "2"
    assert_select "tbody tr:nth-child(2) td:nth-child(2)", text: "Alpha"
    assert_select "tbody tr:nth-child(2) td:nth-child(3)", text: "1"
  end
end
