class PlayersController < ApplicationController
  def index
    @players = Player.order(:name)
    @player = Player.new
  end

  def create
    @player = Player.new(player_params)

    if @player.save
      redirect_to players_path, notice: "Player created."
    else
      @players = Player.order(:name)
      flash.now[:alert] = @player.errors.full_messages.to_sentence
      render :index, status: :unprocessable_entity
    end
  end

  def update
    @player = Player.find(params[:id])

    if @player.update(player_params)
      redirect_to players_path, notice: "Player updated."
    else
      @players = Player.order(:name)
      flash.now[:alert] = @player.errors.full_messages.to_sentence
      render :index, status: :unprocessable_entity
    end
  end

  private

  def player_params
    params.require(:player).permit(:name, :active)
  end
end
