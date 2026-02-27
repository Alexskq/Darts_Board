require "test_helper"

class Matches::CreateFromRankingTest < ActiveSupport::TestCase
  test "creates a match and assigns descending points from the ranking order" do
    players = [
      Player.create!(name: "Alice"),
      Player.create!(name: "Bob"),
      Player.create!(name: "Cara"),
    ]

    match = Matches::CreateFromRanking.call(
      ordered_player_ids: players.map(&:id),
      played_on: Date.new(2026, 2, 25)
    )

    assert_equal Date.new(2026, 2, 25), match.played_on

    ordered_results = match.match_results.order(:position)
    assert_equal players.map(&:id), ordered_results.pluck(:player_id)
    assert_equal [ 1, 2, 3 ], ordered_results.pluck(:position)
    assert_equal [ 3, 2, 1 ], ordered_results.pluck(:points)
  end

  test "rejects rankings with fewer than 2 players" do
    solo_player = Player.create!(name: "Solo")

    assert_no_difference [ "Match.count", "MatchResult.count" ] do
      error = assert_raises(Matches::CreateFromRanking::InvalidRankingError) do
        Matches::CreateFromRanking.call(ordered_player_ids: [ solo_player.id ])
      end

      assert_equal "at least 2 players are required", error.message
    end
  end

  test "rejects rankings with duplicate players" do
    player = Player.create!(name: "Duplicata")
    other_player = Player.create!(name: "Autre")

    assert_no_difference [ "Match.count", "MatchResult.count" ] do
      error = assert_raises(Matches::CreateFromRanking::InvalidRankingError) do
        Matches::CreateFromRanking.call(ordered_player_ids: [ player.id, other_player.id, player.id ])
      end

      assert_equal "duplicate players are not allowed", error.message
    end
  end

  test "rejects rankings containing inactive players" do
    active_player = Player.create!(name: "Actif")
    inactive_player = Player.create!(name: "Inactif", active: false)

    assert_no_difference [ "Match.count", "MatchResult.count" ] do
      error = assert_raises(Matches::CreateFromRanking::InvalidRankingError) do
        Matches::CreateFromRanking.call(ordered_player_ids: [ active_player.id, inactive_player.id ])
      end

      assert_equal "inactive players are not allowed: #{inactive_player.id}", error.message
    end
  end

  test "rejects rankings containing unknown players" do
    player = Player.create!(name: "Known")
    unknown_id = player.id + 1000

    assert_no_difference [ "Match.count", "MatchResult.count" ] do
      error = assert_raises(Matches::CreateFromRanking::InvalidRankingError) do
        Matches::CreateFromRanking.call(ordered_player_ids: [ player.id, unknown_id ])
      end

      assert_equal "unknown player ids: #{unknown_id}", error.message
    end
  end
end
