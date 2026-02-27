class MatchesController < ApplicationController
  before_action :set_match, only: :destroy
  before_action :load_active_players, only: [ :new, :create ]

  def index
    @matches = Match.includes(match_results: :player).order(played_on: :desc, created_at: :desc)
  end

  def new
  end

  def create
    @match = Matches::CreateFromRanking.call(
      ordered_player_ids: params[:ordered_player_ids],
      played_on: match_params[:played_on]
    )
    redirect_to matches_path, notice: "Match created."
  rescue Matches::CreateFromRanking::InvalidRankingError => e
    flash.now[:alert] = e.message
    render :new, status: :unprocessable_entity
  rescue ActiveRecord::RecordInvalid => e
    flash.now[:alert] = e.record.errors.full_messages.to_sentence
    render :new, status: :unprocessable_entity
  end

  def destroy
    @match.destroy
    redirect_to matches_path, notice: "Match deleted."
  end

  private

  def set_match
    @match = Match.find(params[:id])
  end

  def load_active_players
    @active_players = Player.where(active: true).order(:name)
  end

  def match_params
    params.fetch(:match, {}).permit(:played_on)
  end
end
