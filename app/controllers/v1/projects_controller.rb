module V1
  class ProjectsController < ApplicationController
    before_action :authenticate_user!

    def index
      projects = current_user.projects.order(last_updated_at: :desc)
      render json: projects
    end

    def create
      # Ensure validation passes even if frontend sends empty body
      project = current_user.projects.new
      project.name = "New Analysis" if project.name.blank?
      project.save!
      
      render json: project, status: :created
    rescue StandardError => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
    
    def destroy
      project = current_user.projects.find(params[:id])
      project.destroy
      head :no_content
    rescue ActiveRecord::RecordNotFound
      render json: { error: 'Project not found' }, status: :not_found
    rescue StandardError => e
       render json: { error: e.message }, status: :internal_server_error
    end

    def update
        project = current_user.projects.find(params[:id])
        if project.update(project_params)
            render json: project
        else
            render json: { error: project.errors.full_messages }, status: :unprocessable_entity
        end
    rescue ActiveRecord::RecordNotFound
        render json: { error: 'Project not found' }, status: :not_found
    end

    def health
        render json: { status: 'ok', timestamp: Time.current }
    end

    private

    def project_params
        params.require(:project).permit(:name)
    end
  end
end
