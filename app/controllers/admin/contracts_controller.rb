class Admin::ContractsController < Admin::BaseAdminController
  load_and_authorize_resource  # Automatically applies authorization
  before_action :set_contract, only: %i[show edit update destroy]

  # GET /contracts
  def index
    @q = Contract.ransack(params[:q]) # Searching & Sorting
    @contracts = Contract.all
  end

  # GET /contracts/1
  def show
    @invoices = @contract.invoices.order(created_at: :desc) # Fetch invoices related to this contract
  end

  # GET /contracts/new
  def new
    @contract = Contract.new
  end

  # POST /contracts
  def create
    @contract = Contract.new(contract_params)
    if @contract.save
      redirect_to admin_contracts_path, notice: "Contract was successfully created."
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
      redirect_to admin_contracts_path, notice: "Contract was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /contracts/1
  def destroy
    if @contract.destroy
      respond_to do |format|
        format.html { redirect_to admin_contracts_url, notice: "Contract was successfully deleted." }
      end
    else
      respond_to do |format|
        format.html { redirect_to admin_contracts_path, alert: "Failed to delete contract." }
      end
    end
  end

  private
  # Find contract before actions
  def set_contract
    @contract = Contract.find(params[:id])
  end
  # Strong parameters
  def contract_params
    params.require(:contract).permit(:title, :description, :amount, :client_name, :total_amount, :start_date, :end_date, :status)
  end
end