# app/controllers/api/v1/jobs_controller.rb
module Api
  module V1
    class JobsController < ApplicationController
      

      def index
        # byebug
        if Current.company == nil || current_user.role == "admin" ||
           current_user.role == "company_manager"
          @jobs = Job.accessible_by(current_ability) 
        else
          @jobs = Job.accessible_by(current_ability).where(company_id: Current.company.id)
        end
        # byebug
        @q = @jobs.ransack(params[:q])
        @jobs = @q.result(distinct: true).page(params[:page]).per(params[:per_page] || 10)
        render json: {
          jobs: JobSerializer.new(@jobs).serializable_hash[:data],
          meta: pagination_meta(@jobs)
        }, status: :ok
      end

      def create
        if Current.company == nil || current_user.company? == false || current_user != Current.company
          return render json: { error: "Forbidden access" }, status: :forbidden
        end
        @job = current_user.jobs.build(job_params)
        @job.company = current_user
        if params[:job][:document].present?
          @job.build_document(file: params[:job][:document])
        end
        authorize! :create, @job
        if @job.save
          render json: JobSerializer.new(@job).serializable_hash, status: :created
        else
          render json: { errors: @job.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def show
        # byebug
        if current_user.admin? || current_user.company_manager?
          @job = Job.find(params[:id])
        elsif Current.company != nil
          @job = Current.company.jobs.find(params[:id])
        else
          @job = Job.find(params[:id])
        end
        authorize! :show, @job
        render json: JobSerializer.new(@job).serializable_hash, status: :ok
      end

      def update
        if Current.company == nil || current_user.company? == false || current_user != Current.company
          return render json: { error: "Forbidden access" }, status: :forbidden
        end
        @job = current_user.jobs.find(params[:id])
        if params[:job][:document].present?
          @job.build_document(file: params[:job][:document])
        end
        authorize! :update, @job
        if @job.update(job_params)
          render json: JobSerializer.new(@job).serializable_hash, status: :ok
        else
          render json: { errors: @job.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        if current_user.admin? == false && current_user.company_manager? == false && (Current.company == nil || current_user.company? == false)
          return render json: { error: "Forbidden access" }, status: :forbidden
        end
        @job = Job.find(params[:id])
        authorize! :destroy, @job
        @job.destroy
        head :no_content
      end

      private

      def job_params
        params.require(:job).permit(:title, :description, :salary, :location)
      end

      def pagination_meta(collection)
        {
          current_page: collection.current_page,
          next_page: collection.next_page,
          prev_page: collection.prev_page,
          total_pages: collection.total_pages,
          total_count: collection.total_count
        }
      end
    end
  end
end
