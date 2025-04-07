class Admin::UsersController < Admin::BaseAdminController
  before_action :authenticate_user!
  before_action :authorize_admin  # Ensure only Super Admin can access
  before_action :find_user, only: [ :show, :update ]
  before_action :set_user, only: [ :assign_permissions ]


  def index
    # @users = User.where.not(role: "Super-Admin") # Show all users except super admin
    @users = User.all
  end

  # Show user details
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
      flash[:notice] = "User status updated successfully!"
    else
      flash[:alert] = "Invalid status!"
    end
    redirect_to admin_users_path
  end

  def assign_permissions
    if @user.sales_head?
      @user.update(permissions: params[:permissions] || [])
      redirect_to admin_users_path, notice: "Permissions updated successfully."
    else
      redirect_to admin_users_path, alert: "Only Sales-Head permissions can be updated."
    end
  end


  private

  def find_user
    @user = User.find(params[:id])
  end

  def authorize_admin
    unless current_user&.role == "Accountant"
      redirect_to root_path, alert: "Access denied! You must be a Accountant."
    end
  end

  def approve
    if @user.update(status: "approved")
      UserMailer.approval_email(@user).deliver_now  # Send email notification
      flash[:notice] = "#{@user.name} has been approved."
    else
      flash[:alert] = "Error approving the user."
    end
  end

  def reject
    if @user.update(status: "rejected")
      UserMailer.rejection_email(@user).deliver_now  # Send rejection email
      flash[:notice] = "#{@user.name} has been rejected."
    else
      flash[:alert] = "Error rejecting the user."
    end
  end
end