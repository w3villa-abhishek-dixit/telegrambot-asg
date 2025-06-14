require 'httparty'
require 'json'

class GeminiQuizService
  PROMPT = <<~PROMPT.freeze
    You are an expert in Ruby and Ruby on Rails.

    Generate a challenging multiple-choice quiz question for advanced Ruby developers.

    Instructions:
    - The question should focus on advanced Ruby or Rails topics.
    - Provide 4 distinct options (100 characters max).
    - Specify the correct answer index (0-based).
    - Include a brief explanation (200 characters max).

    Output a valid JSON like:
    {
      "question": "...",
      "options": ["A", "B", "C", "D"],
      "correct_option_id": 0,
      "explanation": "..."
    }
  PROMPT

  def self.generate_quiz
    response = HTTParty.post(
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=#{ENV['GEMINI_API_KEY']}",
      headers: { "Content-Type" => "application/json" },
      body: {
        contents: [{ role: "user", parts: [{ text: PROMPT }] }]
      }.to_json
    )

    puts "🔽 Gemini raw response:"
    puts response.body

    begin
      parsed = JSON.parse(response.body)
      content = parsed.dig("candidates", 0, "content", "parts", 0, "text")

      # Strip ```json markdown if present
      cleaned = content.gsub(/\A```json\s*|\s*```\z/, '')
      puts "✅ Cleaned content:\n#{cleaned}"

      JSON.parse(cleaned)
    rescue => e
      puts "❌ JSON parsing error: #{e.message}"
      fallback_quiz
    end
  end

  def self.fallback_quiz
    {
      "question" => "What does `super` do in Ruby?",
      "options" => [
        "Calls parent method",
        "Creates subclass",
        "Defines callback",
        "Opens module"
      ],
      "correct_option_id" => 0,
      "explanation" => "`super` calls the same method from the parent class in Ruby."
    }
  end
end
