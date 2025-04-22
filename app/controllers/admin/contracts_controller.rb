class Admin::ContractsController < Admin::BaseAdminController
  load_and_authorize_resource  
  before_action :set_contract, only: %i[show edit update destroy]
  before_action :sales_user, only: %i[new edit create]

  def index
    if current_user.role == "Sales"
      @contracts = current_user.contracts
    else
      @q = Contract.ransack(params[:q]) 
      @contracts = @q.result(distinct: true)
    end
  end

  def show
    if current_user.role == "Sales" && @contract.user_id != current_user.id
      raise ActiveRecord::RecordNotFound
    end
  end

  def new
    @contract = Contract.new
  end

  def create
    @contract = Contract.new(contract_params)
    if @contract.save
      redirect_to admin_contracts_path, notice: t('contract.created')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @contract.update(contract_params)
      redirect_to admin_contracts_path, notice: t('contract.updated')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @contract.destroy
      respond_to do |format|
        format.html { redirect_to admin_contracts_path, notice: t('contract.deleted') }
      end
    else
      respond_to do |format|
        format.html { redirect_to admin_contracts_path, alert: t('contract.delete_failed') }
      end
    end
  end

  private

  def set_contract
    @contract = current_user.role == "Sales" ? current_user.contracts.find_by(id: params[:id]) : Contract.find_by(id: params[:id])
    raise ActiveRecord::RecordNotFound unless @contract
  end

  def sales_user
    @sales_users = User.where(role: "Sales", status: "approved")
  end

  def contract_params
    params.require(:contract).permit(:title, :description, :amount, :client_name, :total_amount, :start_date, :end_date, :status, :user_id)
  end
end