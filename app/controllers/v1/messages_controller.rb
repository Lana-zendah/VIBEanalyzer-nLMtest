module V1
  class MessagesController < ApplicationController
    before_action :authenticate_user!
    before_action :set_project

    def index
      messages = @project.messages.order(created_at: :asc)
      render json: messages
    end

    def create
      begin
        # 1. Save User Message
        user_message = @project.messages.create!(
          role: 'user',
          content: params[:content]
        )

        # 2. Handle File Upload (Grounding)
        file_path = nil
        if params[:file]
          uploaded_io = params[:file]
          FileUtils.mkdir_p(Rails.root.join('tmp', 'uploads'))
          file_name = "#{Time.now.to_i}_#{uploaded_io.original_filename}"
          file_path = Rails.root.join('tmp', 'uploads', file_name)
          File.open(file_path, 'wb') do |file|
            file.write(uploaded_io.read)
          end
        end

        # 3. Load Recent History (Last 15 messages for context)
        history = @project.messages.where.not(id: user_message.id)
                          .order(created_at: :desc)
                          .limit(15)
                          .reverse
                          .map { |m| { role: m.role, content: m.content } }

        # 4. Call Gemini Service with History
        service = GeminiService.new(@project)
        result = service.call(params[:content], file_path, history)

        # 5. Save Assistant Message
        assistant_message = @project.messages.create!(
          role: 'assistant',
          content: result[:content],
          model_used: result[:model]
        )

        # 6. Optional: Create Persistent Report if command was /report
        report_id = nil
        if params[:content].to_s.strip.start_with?('/report')
          report = @project.reports.create!(
            title: params[:content].to_s.gsub('/report', '').strip.presence || "Analytical Report",
            content: result[:content]
          )
          report_id = report.id
        end

        # 7. Return JSON
        render json: { 
          id: assistant_message.id,
          role: assistant_message.role,
          content: assistant_message.content, 
          model: assistant_message.model_used,
          report_generated: report_id.present?,
          report_id: report_id
        }

      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Project not found' }, status: :not_found
      rescue StandardError => e
        render json: { error: e.message }, status: :internal_server_error
      end
    end

    private

    def set_project
      @project = current_user.projects.find(params[:project_id])
    rescue ActiveRecord::RecordNotFound
      render json: { error: 'Project not found' }, status: :not_found
    end
  end
end
