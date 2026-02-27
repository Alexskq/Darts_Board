class LeaderboardsController < ApplicationController
  def index
    leaderboard_relation = Player
      .where(active: true)
      .left_outer_joins(:match_results)
      .select(
        "players.id",
        "players.name",
        "COALESCE(SUM(match_results.points), 0) AS total_points",
        "COUNT(match_results.id) AS matches_played",
        "COALESCE(SUM(CASE WHEN match_results.position = 1 THEN 1 ELSE 0 END), 0) AS wins"
      )
      .group("players.id")
      .order(Arel.sql("total_points DESC, wins DESC, players.name ASC"))

    @leaderboard_rows = leaderboard_relation.to_a
    @active_players_count = @leaderboard_rows.size
    @total_matches_count = Match.count
    @total_points_distributed = @leaderboard_rows.sum { |row| row.total_points.to_i }
    @top_player = @leaderboard_rows.first
  end
end
