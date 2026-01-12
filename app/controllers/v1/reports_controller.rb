module V1
  class ReportsController < ApplicationController
    before_action :authenticate_user!
    before_action :set_project

    def index
      reports = @project.reports.order(created_at: :desc)
      render json: reports
    end

    def show
      @report = @project.reports.find(params[:id])
      
      respond_to do |format|
        format.json { render json: @report }
        format.pdf do
          render pdf: "report-#{@report.id}",
                 template: "v1/reports/show",
                 layout: "pdf",
                 disposition: "attachment"
        end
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
