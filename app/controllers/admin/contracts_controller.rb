class Admin::ContractsController < Admin::BaseAdminController
  load_and_authorize_resource  # Automatically applies authorization
  before_action :set_contract, only: %i[show edit update destroy]
  before_action :sales_user, only: %i[new edit create]

  # GET /contracts
  def index
    if current_user.role == "Sales"
      @contracts = current_user.contracts
    else
      @q = Contract.ransack(params[:q]) # Searching & Sorting
      # @contracts = Contract.all
      # RSpec Change
      @contracts = @q.result(distinct: true)
    end
  end

  # GET /contracts/1
  # def show
  #   @invoices = @contract.invoices.order(created_at: :desc) # Fetch invoices related to this contract
  # end

  # RSpec Changes

  def show
    # Authorization logic
    if current_user.role == "Sales" && @contract.user_id != current_user.id
      raise ActiveRecord::RecordNotFound
    end
  end

  # GET /contracts/new
  def new
    @contract = Contract.new
  end

  # POST /contracts
  def create
    @contract = Contract.new(contract_params)
    if @contract.save
      # redirect_to admin_contracts_path, notice: "Contract was successfully created."
      redirect_to admin_contracts_path, notice: t('contract.created')
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /contracts/1/edit
  def edit
  end

  # PATCH/PUT /contracts/1
  def update
    if @contract.update(contract_params)
      # redirect_to admin_contracts_path, notice: "Contract was successfully updated."
      redirect_to admin_contracts_path, notice: t('contract.updated')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /contracts/1
  def destroy
    if @contract.destroy
      respond_to do |format|
        # format.html { redirect_to admin_contracts_url, notice: "Contract was successfully deleted." }
        format.html { redirect_to admin_contracts_path, notice: t('contract.deleted') }
      end
    else
      respond_to do |format|
        # format.html { redirect_to admin_contracts_path, alert: "Failed to delete contract." }
        format.html { redirect_to admin_contracts_path, alert: t('contract.delete_failed') }
      end
    end
  end

  private
  # Find contract before actions
  # def set_contract
  #   @contract = Contract.find(params[:id])
  # end

  # def set_contract
  #   @contract = if current_user.role == "Sales"
  #                 current_user.contracts.find(params[:id])
  #               else
  #                 Contract.find(params[:id])
  #               end
  # end

  # RSpec Change
  def set_contract
    # Ensure the current_user is restricted to their own contracts if they are Sales
    @contract = current_user.role == "Sales" ? current_user.contracts.find_by(id: params[:id]) : Contract.find_by(id: params[:id])
  
    # If the contract is not found, raise ActiveRecord::RecordNotFound
    raise ActiveRecord::RecordNotFound unless @contract
  end
  

  def sales_user
    @sales_users = User.where(role: "Sales", status: "approved")
  end


  # Strong parameters
  def contract_params
    params.require(:contract).permit(:title, :description, :amount, :client_name, :total_amount, :start_date, :end_date, :status, :user_id)
  end
end