module TenantScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_tenant
  end

  private

  def set_tenant
    sub = request.subdomain.to_s
    # byebug
    if sub == "admin"
      Current.company =  current_user
    elsif sub.match?(/\A\d+\z/)
      company = User.find_by(id: sub.to_i, role: :company)
      unless company
        render json: { error: "Company not found" }, status: :not_found and return
      end
      Current.company = company
    else
      Current.company = nil
    end

    Current.user = current_user if respond_to?(:current_user)
  end
end