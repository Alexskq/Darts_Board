module Matches
  class CreateFromRanking
    class InvalidRankingError < StandardError; end

    def self.call(ordered_player_ids:, played_on: Date.current)
      new(ordered_player_ids: ordered_player_ids, played_on: played_on).call
    end

    def initialize(ordered_player_ids:, played_on: Date.current)
      @ordered_player_ids = ordered_player_ids
      @played_on = played_on
    end

    def call
      player_ids = normalize_player_ids
      validate_player_ids!(player_ids)

      Match.transaction do
        match = Match.new(played_on: played_on)
        total_players = player_ids.size

        player_ids.each_with_index do |player_id, index|
          match.match_results.build(
            player_id: player_id,
            position: index + 1,
            points: total_players - index
          )
        end

        match.save!
        match
      end
    end

    private

    attr_reader :ordered_player_ids, :played_on

    def normalize_player_ids
      Array(ordered_player_ids).map do |player_id|
        Integer(player_id)
      rescue ArgumentError, TypeError
        raise InvalidRankingError, "player_ids must contain valid integer ids"
      end
    end

    def validate_player_ids!(player_ids)
      raise InvalidRankingError, "at least 2 players are required" if player_ids.size < 2
      raise InvalidRankingError, "duplicate players are not allowed" if player_ids.uniq.size != player_ids.size

      players_by_id = Player.where(id: player_ids).index_by(&:id)
      missing_ids = player_ids - players_by_id.keys
      raise InvalidRankingError, "unknown player ids: #{missing_ids.join(', ')}" if missing_ids.any?

      inactive_ids = player_ids.select { |id| !players_by_id[id].active? }
      raise InvalidRankingError, "inactive players are not allowed: #{inactive_ids.join(', ')}" if inactive_ids.any?
    end
  end
end
