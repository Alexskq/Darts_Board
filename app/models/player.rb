class Player < ApplicationRecord
  has_many :match_results, inverse_of: :player

  validates :name, presence: true, uniqueness: true
end
