class Api::TestQuizController < ApplicationController
  def send_now
    TelegramService.send_quiz
    render json: { status: "Quiz sent!" }
  end
end
