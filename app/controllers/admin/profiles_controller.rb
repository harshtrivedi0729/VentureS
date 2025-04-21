class Admin::ProfilesController < Admin::BaseAdminController
  skip_before_action :verify_authenticity_token, only: [ :update ]  # Disable CSRF only for update

  before_action :authenticate_user!
  before_action :set_user

  def account
    render :account
  end

  def show
    render :account
  end

  def update
    if @user.update(user_params.except(:email))

      # flash[:notice] = t("account.update_success")
      flash[:notice] = t("account.update_success")
      redirect_to account_path

    else
      # flash[:alert] = t("account.update_failure")
      flash[:alert] = t("account.update_failure")
      render :account, status: :unprocessable_entity
    end
  end

  private

  def set_user
    @user = current_user
  end

  def user_params
    params.require(:user).permit(:name, :email, :phone, :company_name, :address, :city, :image, :role, :status)
  end
end
