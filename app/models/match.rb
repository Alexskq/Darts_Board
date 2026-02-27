class Match < ApplicationRecord
  has_many :match_results, -> { order(:position) }, dependent: :destroy, inverse_of: :match

  validates :played_on, presence: true
  validate :at_least_two_results

  private

  def at_least_two_results
    kept_results_count = match_results.reject(&:marked_for_destruction?).size
    return if kept_results_count >= 2

    errors.add(:match_results, "must include at least 2 players")
  end
end
