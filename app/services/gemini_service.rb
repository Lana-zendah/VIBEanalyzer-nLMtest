class GeminiService
  require 'net/http'
  require 'json'

  class Error < StandardError; end
  class RateLimitError < Error; end

  def initialize(project)
    @project = project
  end

  MODELS = ['gemini-2.5-flash', 'gemini-2.5-flash-lite'].freeze

  def call(user_input, file_path = nil, history = [])
    # 1. Extract Full Text Context (Grounding)
    file_context = ""
    if file_path && File.exist?(file_path)
      file_context = extract_text_from_file(file_path)
    end

    # 2. Build Prompt
    full_prompt = build_prompt(user_input, file_context)

    # 3. Generate Response with Fallback Loop
    response = nil
    model_used = nil

    MODELS.each_with_index do |model, index|
      begin
        model_used = model
        Rails.logger.info "[GeminiService] Calling #{model} (v1beta)..."
        response = generate_response(model, full_prompt, history)
        break # Success!
      rescue => e
        # Catch 429, 503, and 404 (to handle model unavailability)
        is_retryable = e.message.include?('429') || e.message.include?('503') || e.message.include?('404') || e.is_a?(RateLimitError)
        
        if is_retryable && index < MODELS.size - 1
          next_model = MODELS[index + 1]
          msg = "[GeminiService] Model #{model} failed (#{e.message.truncate(50)}), falling back to #{next_model}..."
          Rails.logger.warn msg
          puts msg
          next
        else
          raise e
        end
      end
    end

    { content: response, model: model_used }
  end

  private

  def extract_text_from_file(path)
    path = path.to_s # Fix Pathname NoMethodError
    ext = File.extname(path).downcase
    text_content = ""

    begin
      case ext
      when '.csv'
        csv_data = File.read(path)
        text_content = "CSV Data:\n#{csv_data}"
      when '.xlsx', '.xls'
        require 'roo'
        xlsx = Roo::Spreadsheet.open(path)
        text_content = "Excel Data (Sheet 1):\n#{xlsx.sheet(0).to_csv}"
      else
        text_content = "File Content:\n#{File.read(path)}"
      end
    rescue StandardError => e
      Rails.logger.error "Parser Error: #{e.message}"
      text_content = "[Error reading file: #{e.message}]"
    end
    
    text_content.truncate(100000) # Safety cap for context window
  end

  def build_prompt(input, file_context)
    system_instruction = <<~RULES
      You are VIBEanalyzer, a professional statistical analysis engine.
      
      #{file_context.present? ? "BELOW IS THE DATA FOR ANALYSIS:" : ""}
      #{file_context}
      
      STRICT OPERATING RULES:
      1. GREETING STRATEGY:
         - If user sends a simple greeting ("Hi", "Hello"), respond with a short, friendly greeting: "Hello! How can I help you today?"
         - For ALL other queries (especially data analysis), Start the response with a formal, context-aware 1-sentence acknowledgement directly addressing the query (e.g., "The requested analysis regarding the variable distributions is provided below," or "in response to...") WITHOUT using "I", "me", or "my".
      2. DYNAMIC STRUCTURING (Adapt to the specific query):
         - Always organize the response logically.
         - Use clear **Headers** (e.g., # Main Title, ## Subsections).
         - Include a **Summary/Key Findings** section first if the analysis is complex.
         - Use **Tables** and **Bulleted Lists** to make data readable.
         - Ensure the answer is comprehensive and covers all aspects of the user's request.
      3. NO PERSONA: Do NOT use "I", "me", or "my" anywhere. Use passive voice.
      4. STRICT GFM TABLES: Every table MUST follow GitHub Flavored Markdown with separator row (e.g., |---|---|).
      5. MATH & ALIGNMENT: Use $$ for block math and $ for inline math. Use \begin{array} for statistical tables.
      6. SYMBOL ESCAPING: Always escape underscores in math blocks (e.g., x\_i, not x_i).
      7. DATA INTEGRITY: Use EXACT column names and analyze the FULL dataset.
      8. TONE: Strictly professional, academic, and precise. Avoid casual language.
    RULES

    if input.to_s.strip.start_with?('/report')
      system_instruction += <<~REPORT_RULES
        
        REPORT FORMATTING REQUIRED:
        - HIERARCHY: Start with a '# [Descriptive Context-Aware Title]', then use '## Section Headers'.
        - SUMMARY: Begin with '**Key Findings**' as a bulleted list before detailed stats.
        - STYLING: Use **bold** for major variables (e.g., **Age**, **Score**). Use code blocks for specific coefficients.
        - STYLING: Use **bold** for major variables (e.g., **Age**, **Score**). Use code blocks for specific coefficients.
        - NO GREETING: Ignore the global greeting rule. MUST NOT include any conversational introduction. Start directly with the report title '# ...'.
        - NO PAGE BREAKS: Do NOT include \newpage or CSS page-break commands. Flow continuously.
        - NO TRAILING SPACE: Ensure the response ends immediately after the last period/character. No trailing newlines.
      REPORT_RULES
    end

    <<~TEXT
      #{system_instruction}
      
      User Query: #{input}
    TEXT
  end

  def create_client(model)
    api_key = ENV['GEMINI_API_KEY']
    if api_key.blank? && File.exist?(Rails.root.join('.env'))
      env_content = File.read(Rails.root.join('.env'))
      api_key = env_content[/GEMINI_API_KEY=(.*)/, 1]&.gsub(/^["']|["']$/, '')&.strip
    end
    api_key = api_key.to_s.strip

    Gemini.new(
      credentials: {
        service: 'generative-language-api',
        api_key: api_key,
        version: 'v1beta' # Explicitly set v1beta
      },
      options: { model: model }
    )
  end

  def generate_response(model, current_prompt, history = [])
    client = create_client(model)
    
    gemini_history = history.map do |msg|
      {
        role: msg[:role] == 'assistant' ? 'model' : 'user',
        parts: [{ text: msg[:content] }]
      }
    end

    gemini_history << { role: 'user', parts: [{ text: current_prompt }] }

    # Switching to generate_content (non-streaming) for better reliability
    result = client.generate_content({
      contents: gemini_history
    })

    # Robust extraction from gem response
    if result.is_a?(Hash)
      result.dig('candidates', 0, 'content', 'parts', 0, 'text') || "Error: Empty response"
    else
      # Try accessing as object if result is not a hash
      result.candidates[0].content.parts[0].text rescue "Error: Malformed result from Gemini"
    end
  rescue StandardError => e
    Rails.logger.error "Gemini API Full Error: #{e.inspect}"
    # If the gem supports error bodies, log them
    if e.respond_to?(:response) && e.response.respond_to?(:body)
      Rails.logger.error "Gemini API Response Body: #{e.response.body}"
    end

    if e.message.include?('429') || e.message.include?('ResourceExhausted')
      raise RateLimitError, "Gemini API Rate Limit: #{e.message}"
    end
    raise Error, "Gemini API Error: #{e.message}"
  end
end
