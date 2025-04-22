class Admin::UsersController < Admin::BaseAdminController
  before_action :authenticate_user!
  before_action :authorize_admin  
  before_action :find_user, only: [ :show, :update ]
  before_action :set_user, only: [ :assign_permissions ]

  def index
    @users = User.all
  end

  def show
  end

  def update
    if params[:status].present? && User::STATUSES.include?(params[:status])
      @user.update(status: params[:status])
      if params[:status] == "approved"
        approve
      else
        reject
      end
      flash[:notice] = t('user.status_updated')
    else
      flash[:alert] = t('user.invalid_status')

    end
    redirect_to admin_users_path
  end
  
  def assign_permissions
    if @user.sales_head?
      @user.update(permissions: params[:permissions] || [])
      redirect_to admin_users_path, notice: t('user.permissions_updated')
    else
      redirect_to admin_users_path, alert: t('user.sales_head_only_permissions')
    end
  end

  private

  def find_user
    @user = User.find(params[:id])
  end

  def authorize_admin
    unless current_user&.role == "Accountant"
      redirect_to root_path, alert: t('user.access_denied')
    end
  end

  def approve
    if @user.update(status: "approved")
      UserMailer.approval_email(@user).deliver_now  
      flash[:notice] = t('user.approved', name: @user.name)
    else
      flash[:alert] = t('user.approve_error')
    end
  end

  def reject
    if @user.update(status: "rejected")
      UserMailer.rejection_email(@user).deliver_now 
      flash[:notice] = t('user.rejected', name: @user.name)
    else
      flash[:alert] = t('user.reject_error')
    end
  end
  
  def set_user
    @user = User.find(params[:id])
  end
end