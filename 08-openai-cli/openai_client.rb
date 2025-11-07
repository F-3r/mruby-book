# OpenAI API Client
#
# A simple client for OpenAI's Chat Completion API

class OpenAIClient
  attr_reader :api_key, :model, :api_url

  def initialize(api_key, model = 'gpt-3.5-turbo', api_url = nil)
    @api_key = api_key
    @model = model
    @api_url = api_url || 'https://api.openai.com/v1/chat/completions'
    @max_tokens = 500
    @temperature = 0.7
  end

  def set_max_tokens(tokens)
    @max_tokens = tokens
  end

  def set_temperature(temp)
    @temperature = temp
  end

  def chat(prompt, system_message = nil)
    # Build messages array
    messages = []

    if system_message
      messages << {
        'role' => 'system',
        'content' => system_message
      }
    end

    messages << {
      'role' => 'user',
      'content' => prompt
    }

    # Build request payload
    payload = {
      'model' => @model,
      'messages' => messages,
      'max_tokens' => @max_tokens,
      'temperature' => @temperature
    }

    # Make API request
    response = make_request(payload)

    # Parse and return
    parse_response(response)
  end

  private

  def make_request(payload)
    # Create HTTP client
    http = SimpleHttp.new(@api_url, {})

    # Set headers
    http.set_header('Content-Type', 'application/json')
    http.set_header('Authorization', "Bearer #{@api_key}")

    # Convert payload to JSON
    json_payload = JSON.generate(payload)

    # Make POST request
    response = http.request('POST', json_payload)

    {
      'status' => response.code,
      'body' => response.body,
      'headers' => response.header
    }
  rescue => e
    {
      'error' => e.message,
      'status' => 0
    }
  end

  def parse_response(response)
    # Check for HTTP errors
    if response['error']
      return {
        'success' => false,
        'error' => "Network error: #{response['error']}"
      }
    end

    status = response['status'].to_i

    if status != 200
      return {
        'success' => false,
        'error' => "HTTP #{status}",
        'body' => response['body']
      }
    end

    # Parse JSON response
    begin
      data = JSON.parse(response['body'])

      # Check for API errors
      if data['error']
        return {
          'success' => false,
          'error' => "API error: #{data['error']['message']}"
        }
      end

      # Extract the message content
      if data['choices'] && data['choices'][0] && data['choices'][0]['message']
        content = data['choices'][0]['message']['content']

        return {
          'success' => true,
          'content' => content,
          'model' => data['model'],
          'usage' => data['usage']
        }
      else
        return {
          'success' => false,
          'error' => 'Unexpected response format'
        }
      end
    rescue => e
      return {
        'success' => false,
        'error' => "Failed to parse response: #{e.message}"
      }
    end
  end
end
