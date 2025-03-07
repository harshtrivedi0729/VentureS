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


































# class Admin::UsersController < ApplicationController
#   before_action :authenticate_user!
#   # before_action :check_admin
#   before_action :authorize_admin  # Ensure user is a super admin


#   def index
#     # @pending_users = User.where(status: 'pending')
#     @users = User.where.not(role: "Super-Admin") # Only show non-admin users
#   end

#     # Show user details
#     def show
#       @user = User.find(params[:id])
#     end

#   def approve

#     user = User.find(params[:id])
#     if user.update(status: "approved")
#       UserMailer.approval_email(user).deliver_now  # Send email notification
#       flash[:notice] = "#{user.name} has been approved."
#     else
#       flash[:alert] = "Error approving the user."
#     end
#     redirect_to admin_users_path
#     # user = User.find(params[:id])
#     # user.update(status: "approved") # Assuming you use a status field
#     # UserMailer.approval_email(user).deliver_now # Notify user
#     # redirect_to admin_users_path, notice: "User approved successfully."
#     # user = User.find(params[:id])
#     # user.update(status: 'approved')
#     # UserMailer.with(user: user).approval_email.deliver_now
#     # redirect_to admin_users_path, notice: 'User approved successfully'
#   end

#   def reject

#     user = User.find(params[:id])
#     if user.update(status: "rejected")
#       UserMailer.rejection_email(user).deliver_now  # Send rejection email
#       flash[:notice] = "#{user.name} has been rejected."
#     else
#       flash[:alert] = "Error rejecting the user."
#     end
#     redirect_to admin_users_path
#     # user = User.find(params[:id])
#     # user.update(status: "rejected")
#     # UserMailer.rejection_email(user).deliver_now
#     # redirect_to admin_users_path, notice: "User rejected successfully."
#     # user = User.find(params[:id])
#     # user.update(status: 'rejected')
#     # UserMailer.with(user: user).rejection_email.deliver_now
#     # redirect_to admin_users_path, alert: 'User rejected successfully'
#   end

#   def update
#     @user = User.find(params[:id])
#     if params[:status].present? && User::STATUSES.include?(params[:status])
#       @user.update(status: params[:status])
#       flash[:notice] = "User status updated successfully!"
#     else
#       flash[:alert] = "Invalid status!"
#     end
#     redirect_to admin_users_path
#   end
  

#   private

#   def authorize_admin
#     unless current_user.present? && current_user.role == "Super-Admin"
#       flash[:alert] = "Access denied! You must be a Super-Admin."
#       redirect_to root_path
#     end
#     # unless current_user.role == "Super-Admin"
#     #   redirect_to root_path, alert: "Access denied!"
#     # end
#   end

#   # def check_admin
#   #   redirect_to root_path, alert: 'Access denied' unless current_user.role == 'Super Admin'
#   # end

#   def authorize_admin
#     unless current_user.present? && current_user.role == "Super-Admin"
#       flash[:alert] = "Access denied! You must be a Super-Admin."
#       redirect_to root_path
#     end
#   end
# end
