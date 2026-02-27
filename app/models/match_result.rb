class MatchResult < ApplicationRecord
  belongs_to :match, inverse_of: :match_results
  belongs_to :player, inverse_of: :match_results

  validates :match, :player, :position, :points, presence: true
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validates :points, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :player_id, uniqueness: { scope: :match_id }
  validates :position, uniqueness: { scope: :match_id }
end
