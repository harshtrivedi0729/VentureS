class ContractsController < ApplicationController
  before_action :set_contract, only: %i[show edit update destroy]

  # GET /contracts
  def index
    @q = Contract.ransack(params[:q]) # Searching & Sorting
    # @contracts = @q.result.page(params[:page]).per(5) # Pagination (5 per page)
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
      redirect_to contracts_path, notice: "Contract was successfully created."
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
      redirect_to contracts_path, notice: "Contract was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /contracts/1
  def destroy
    if @contract.destroy
      respond_to do |format|
        format.html { redirect_to contracts_url, notice: "Contract was successfully deleted." }
      end
    else
      respond_to do |format|
        format.html { redirect_to contracts_path, alert: "Failed to delete contract." }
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








# ------------------------------------------------------------------------------------------------------------


# class ContractsController < ApplicationController
#   before_action :set_contract, only: %i[show edit update destroy]

#   # GET /contracts
#   # def index
#   #   @contracts = Contract.all
#   # end

#   def index
#     @q = Contract.ransack(params[:q]) # Searching & Sorting
#     @contracts = @q.result.page(params[:page]).per(5) # Pagination (10 per page)
#   end

#   # GET /contracts/1
#   def show
#   end

#   # GET /contracts/new
#   def new
#     @contract = Contract.new
#   end

#   # POST /contracts
#   def create
#     @contract = Contract.new(contract_params)
#     if @contract.save
#       # redirect_to @contract, notice: "Contract was successfully created."
#       redirect_to contracts_path, notice: "Contract was successfully created."
#     else
#       render :new, status: :unprocessable_entity
#     end
#   end

#   # GET /contracts/1/edit
#   def edit
#   end

#   # PATCH/PUT /contracts/1
#   def update
#     if @contract.update(contract_params)
#       # redirect_to @contract, notice: "Contract was successfully updated."
#       redirect_to contracts_path, notice: "Contract was successfully updated."
#     else
#       render :edit, status: :unprocessable_entity
#     end
#   end

  # DELETE /contracts/1
  # def destroy
  #   @contract.destroy
  #   # redirect_to contracts_url, notice: "Contract was successfully deleted."
  #   redirect_to contracts_path, notice: "Contract was successfully deleted."
  # end

  # def destroy
  #   @contract = Contract.find(params[:id])
  #   @contract.destroy
  
  #   respond_to do |format|
  #     format.html { redirect_to contracts_path, notice: "Contract was successfully deleted." }
  #     format.json { head :no_content }
  #   end
  # end

  # def destroy
  #   @contract = Contract.find(params[:id])
  #   if @contract.destroy
  #     respond_to do |format|
  #       format.html { redirect_to contracts_path, notice: "Contract was successfully deleted." }
  #       format.turbo_stream { render turbo_stream: turbo_stream.remove(@contract) }
  #       format.json { head :no_content }
  #     end
  #   else
  #     respond_to do |format|
  #       format.html { redirect_to contracts_path, alert: "Failed to delete contract." }
  #       format.json { render json: @contract.errors, status: :unprocessable_entity }
  #     end
  #   end
  # end

  # def destroy
  #   @contract = Contract.find(params[:id])
  #   if @contract.destroy
  #     flash[:notice] = "Contract was successfully deleted."
  #     redirect_to contracts_path
  #   else
  #     flash[:alert] = "Failed to delete contract."
  #     redirect_to contract_path(@contract)
  #   end
  # end
  

#   def destroy
#     @contract = Contract.find(params[:id])
#     @contract.destroy
#     respond_to do |format|
#       format.html { redirect_to contracts_url, notice: "Contract was successfully deleted." }
#       # format.turbo_stream { render turbo_stream: turbo_stream.remove("contract-#{params[:id]}") }
#       # format.json { head :no_content }
#     end
#   end
  
#   private

#   # Find contract before actions
#   def set_contract
#     @contract = Contract.find(params[:id])
#   end

#   # Strong parameters
#   def contract_params
#     params.require(:contract).permit(:title, :description, :client_name, :amount, :start_date, :end_date, :status)
#   end
# end
