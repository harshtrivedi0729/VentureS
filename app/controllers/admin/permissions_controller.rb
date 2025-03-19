class Admin::PermissionsController < ApplicationController
  before_action :set_sales_heads, only: [:index]

  def index
    # This will load all Sales-Heads for display
  end

  def update
    @sales_head = User.find(params[:id])
    if @sales_head.sales_head?
      @sales_head.update(permissions: params[:permissions])
      flash[:success] = "Permissions updated successfully!"
    else
      flash[:error] = "User is not a Sales-Head."
    end
    redirect_to admin_permissions_path
  end

  private

  def set_sales_heads
    @sales_heads = User.where(role: "Sales-Head")
  end
end





# class Admin::PermissionsController < ApplicationController
#   before_action :set_users, only: [:index, :update]
#   before_action :set_user, only: [:index, :update]

#   # def index
#   #   # Show the permission management page
#   # end

#   def index
#     @users = User.where(role: 'Sales-Head')  # Only fetch Sales-Head users
#     @user = @users.find_by(id: params[:user_id]) || @users.first
#   end
  


#   def update
#     if @user.update(permissions: params[:permissions] || [])
#       flash[:success] = "Permissions updated successfully"
#     else
#       flash[:error] = "Failed to update permissions"
#     end
#     redirect_to admin_permissions_path
#   end

#   # def update
#   #   @user = User.find_by(id: params[:id])
  
#   #   if @user.nil?
#   #     redirect_to admin_permissions_path, alert: "User not found!"
#   #     return
#   #   end
  
#   #   if @user.update(permissions: params[:permissions])
#   #     flash[:notice] = "Permissions updated successfully!"
#   #   else
#   #     flash[:alert] = "Failed to update permissions: #{@user.errors.full_messages.join(', ')}"
#   #   end
  
#   #   redirect_to admin_permissions_path
#   # end
  



#   # def update
#   #   if @user.update(permissions: params[:permissions] || [])
#   #     redirect_to admin_permissions_path(user_id: @user.id), notice: t('permissions.updated_successfully')
#   #   else
#   #     flash[:alert] = t('permissions.update_failed')
#   #     render :index
#   #   end
#   # end

#   # def update
#   #   # @user = User.find(params[:id])  # Ensure correct user is found
#   #   @user.permissions = params[:permissions] || []  # Update permissions
#   #   if @user.save
#   #     flash[:success] = "Permissions updated successfully"
#   #   else
#   #     flash[:error] = "Failed to update permissions"
#   #   end
#   #   redirect_to admin_permissions_path  # Redirect to the permissions page
#   # end

#     # def update
#     #   @user = User.find(params[:id])  # Ensure :id is being passed
#     #   @user.permissions = params[:permissions] || []  # Update permissions
#     #   if @user.save
#     #     flash[:success] = "Permissions updated successfully"
#     #   else
#     #     flash[:error] = "Failed to update permissions"
#     #   end
#     #   redirect_to admin_permissions_path  # Redirect back to permissions page
#     # end

  

#   private

#   def set_users
#     # Load only Sales-Head users (Super Admin has all permissions and doesn't need to be assigned)
#     @users = User.where(role: 'Sales-Head')
#   end

#   def set_user
#     # Select a Sales-Head user, default to the first one if not provided
#     @user = User.find_by(id: params[:user_id]) || @users.first
#     unless @user
#       flash[:error] = "User not found"
#       redirect_to admin_permissions_path
#     end
#   end
# end


# --------------------------------


# class Admin::PermissionsController < ApplicationController
#   before_action :set_user

#   def index
#   end

#   def update
#     @user.update(permissions: params[:permissions] || [])
#     redirect_to admin_permissions_path, notice: t('permissions.updated_successfully')
#   end

#   private

#   def set_user
#     @user = User.find(params[:user_id] || current_user.id)  # Assume Super Admin manages permissions
#   end
# end
