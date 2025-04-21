class Admin::PermissionsController < Admin::BaseAdminController
  before_action :set_sales_heads, only: [ :index ]

  def index
  end

  def update
    @sales_head = User.find(params[:id])
    if @sales_head.sales_head?
      @sales_head.update(permissions: params[:permissions])
      # flash[:success] = "Permissions updated successfully!"
      flash[:success] = t('permissions.updated_successfully')
    else
      # flash[:error] = "User is not a Sales-Head."
      flash[:error] = t('user.not_sales_head')
    end
    redirect_to admin_permissions_path
  end

  private

  def set_sales_heads
    @sales_heads = User.where(role: "Sales-Head")
  end
end