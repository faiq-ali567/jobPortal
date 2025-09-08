module Api
  module V1
    class ApplicationsController < ApplicationController
      

      def create
        if Current.company == nil || current_user.candidate? == false
          return render json: { error: "Forbidden access" }, status: :forbidden
        end
        @job = Current.company.jobs.find(params[:job_id])
        @application = @job.applications.build(application_params)
        @application.user = current_user
        @application.company = @job.company
        authorize! :create, @application
        if params[:application][:document].present?
          @application.build_document(file: params[:application][:document])
        end
        if @application.save
          JobApplicationMailer.with(application: @application).created_email.deliver_later
          render json: ApplicationSerializer.new(@application).
          serializable_hash, status: :ok
        else
          render json: {errors: @application.errors.full_messages}, status: :unprocessable_entity
        end
      end

      def destroy
        @application = Application.find(params[:id])
        authorize! :destroy, @application 
        @application.destroy
        render json: { message: "Application deleted successfully" }, status: :ok
      end

      def get_all # http://127.0.0.1:3001/api/v1/applications/get_all
        # byebug
        if Current.company == nil or current_user.company? || current_user.admin? || current_user.user_manager?
          @applications = Application.accessible_by(current_ability)
        else
          @applications = Application.joins(:job)
                         .where(jobs: { company_id: Current.company.id }, user_id: current_user.id)
        end
        @q = @applications.ransack(params[:q])
        @applications = @q.result(distinct: true)

        @applications.each { |app| authorize! :read, app }

        render json: ApplicationSerializer.new(@applications).serializable_hash, status: :ok
      end


      def index
        if Current.company == nil
          return render json: { error: "Forbidden access" }, status: :forbidden
        end
        # byebug
        if current_user.admin? || current_user.user_manager?
          @applications = Job.find(params[:job_id]).applications
        else
          @applications = Current.company.jobs.find(params[:job_id]).
            applications
        end
        @applications = @applications.
        accessible_by(current_ability)

        @q = @applications.ransack(params[:q])
        @applications = @q.result(distinct: true)

        render json: ApplicationSerializer.new(@applications).serializable_hash, status: :ok
      end

       def change_status
        if Current.company == nil
          return render json: { error: "Forbidden access" }, status: :forbidden
        end
        @application = Application.find_by(id: params[:id], company_id: Current.company.id)
        authorize! :change_status, @application
        
        if @application.update(status: params[:status])
          JobApplicationMailer.with(application: @application).status_changed_email.deliver_later
          render json: ApplicationSerializer.new(@application).serializable_hash, status: :ok
        else
          render json: { errors: @application.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def show
        if Current.company == nil
          return render json: { error: "Forbidden access" }, status: :forbidden
        end
        if current_user.admin? || current_user.user_manager?
          @application = Application.find(params[:id])
        else
          @application = Application.find_by(id: params[:id], company_id: Current.company.id)
        end
        authorize! :show, @application
        render json: ApplicationSerializer.new(@application).serializable_hash, status: :ok
      end



      def application_params
        params.require(:application).permit(:cgpa, :yoe, :name, :age)
      end
    end
  end

end