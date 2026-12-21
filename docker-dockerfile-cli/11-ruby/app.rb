require "httparty"

begin
  response = HTTParty.get("https://catfact.ninja/fact", timeout: 12)
  abort "Запрос не удался: HTTP #{response.code}." unless response.success?

  data = response.parsed_response
  fact = data.is_a?(Hash) ? data["fact"] : nil
  abort "В ответе не оказалось факта о котах." unless fact.is_a?(String) && !fact.strip.empty?

  puts "🐱 Случайный факт о котах: #{fact}"
rescue SocketError, IOError, SystemCallError, Timeout::Error, OpenSSL::SSL::SSLError, JSON::ParserError => error
  abort "Ошибка запроса: #{error.message}"
end
