require 'telegram/bot'

class TelegramService
  def self.send_quiz
    quiz_data = GeminiQuizService.generate_quiz

    Telegram::Bot::Client.run(ENV['TOKEN']) do |bot|
      bot.api.send_poll(
        chat_id: ENV['CHAT_ID'],
        question: quiz_data["question"],
        options: quiz_data["options"],
        type: "quiz",
        correct_option_id: quiz_data["correct_option_id"],
        explanation: quiz_data["explanation"],
        is_anonymous: false
      )
      puts "✅ Quiz sent to Telegram!"
    rescue => e
      puts "❌ Telegram API Error: #{e.message}"
    end
  end
end
