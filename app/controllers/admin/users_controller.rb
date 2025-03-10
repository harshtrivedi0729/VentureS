class Admin::UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_admin  # Ensure only Super Admin can access

  def index
    # @users = User.where.not(role: "Super-Admin") # Show all users except super admin
    @users = User.all
    @user = User.new # Add this line to initialize @user
  end

  # Show user details
  def show
    @user = User.find(params[:id])
  end

  def approve
    @user = User.find(params[:id])
    if @user.update(status: "approved")
      UserMailer.approval_email(@user).deliver_now  # Send email notification
      flash[:notice] = "#{@user.name} has been approved."
    else
      flash[:alert] = "Error approving the user."
    end
    redirect_to admin_users_path
  end

  def reject
    @user = User.find(params[:id])
    if @user.update(status: "rejected")
      UserMailer.rejection_email(@user).deliver_now  # Send rejection email
      flash[:notice] = "#{@user.name} has been rejected."
    else
      flash[:alert] = "Error rejecting the user."
    end
    redirect_to admin_users_path
  end

  def update
    @user = User.find(params[:id])
    if params[:status].present? && User::STATUSES.include?(params[:status])
      @user.update(status: params[:status])
      flash[:notice] = "User status updated successfully!"
    else
      flash[:alert] = "Invalid status!"
    end
    redirect_to admin_users_path
  end
  

  private

  def authorize_admin
    unless current_user&.role == "Accountant"
      redirect_to root_path, alert: "Access denied! You must be a Accountant."
    end
  end
end


























