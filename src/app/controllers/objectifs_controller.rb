class ObjectifsController < ApplicationController
  before_action :authenticate_user!

  def update
    if current_user.update(step_goal: params.dig(:user, :step_goal))
      redirect_to root_path, notice: t("mesures.objectif"), status: :see_other
    else
      redirect_to root_path, alert: current_user.errors.full_messages.first, status: :see_other
    end
  end
end
