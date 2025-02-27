class InvoicesController < ApplicationController
  before_action :set_contract, only: [:index, :new, :create]
  before_action :set_invoice, only: [:show, :edit, :update, :destroy, :mark_as_paid]

  # ✅ List all invoices (Under a contract or all invoices)
  def index
    if params[:contract_id].present?  # Check if a specific contract is provided
      @contract = Contract.find_by(id: params[:contract_id])  # Use find_by to avoid errors
      if @contract
        @invoices = @contract.invoices.order(created_at: :desc).page(params[:page]).per(5)
      else
        flash[:alert] = "Contract not found."
        redirect_to contracts_path and return
      end
    else  # Show all invoices
      @invoices = Invoice.includes(:contract).order(created_at: :desc).page(params[:page]).per(5)
    end
  end
  
  # def index
  #   if params[:contract_id]  # Check if accessing via a specific contract
  #     @contract = Contract.find(params[:contract_id])
  #     @invoices = @contract.invoices.order(created_at: :desc).page(params[:page]).per(5)
  #   else  # Show all invoices
  #     @invoices = Invoice.includes(:contract).order(created_at: :desc).page(params[:page]).per(5)
  #   end
  # end
  # def index
  #   if @contract  # Nested under a contract
  #     @invoices = @contract.invoices.order(created_at: :desc).page(params[:page]).per(5)
  #   else  # Accessed independently
  #     @invoices = Invoice.includes(:contract).order(created_at: :desc).page(params[:page]).per(5)
  #   end
  # end

  # ✅ Show a single invoice
  def show
  end

  # ✅ Render form for a new invoice
  def new
    # @contract = Contract.find(params[:contract_id]) # Ensure contract_id is provided
    # @invoice = @contract.invoices.new
    if params[:contract_id].present?
      @contract = Contract.find(params[:contract_id])
      @invoice = @contract.invoices.new
      # @invoice = @contract.invoices.build  # Pre-fill contract_id
    else
      @invoice = Invoice.new
    end
  end
  # def new
  #   if @contract.status != "active"
  #     redirect_to contracts_path, alert: "Invoices can only be created for active contracts."
  #     return
  #   end
  #   @invoice = @contract.invoices.new
  # end

  # ✅ Create a new invoice
  def create
    if @contract.status != "active"
      redirect_to contracts_path, alert: "Invoices can only be created for active contracts."
      return
    end

    @invoice = @contract.invoices.new(invoice_params)
    if @invoice.save
      @contract.update_status_if_fully_paid
      redirect_to contract_path(@contract), notice: "Invoice created successfully."
    else
      flash.now[:alert] = "Failed to create invoice. Please fix the errors."
      render :new, status: :unprocessable_entity
    end
  end

  # ✅ Render edit form for an invoice
  def edit
  end

  # ✅ Update an invoice
  def update
    if @invoice.update(invoice_params)
      redirect_to contract_path(@contract), notice: "Invoice updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # ✅ Delete an invoice
  def destroy
    if @invoice.destroy
      redirect_to contract_path(@contract), notice: "Invoice deleted successfully."
    else
      redirect_to contract_path(@contract), alert: "Failed to delete invoice."
    end
  end


  # ✅ Mark invoice as paid
  def mark_as_paid
    @invoice = Invoice.find(params[:id])  # Find the invoice
  
    if @invoice.status.to_i == 0  # Ensure status is compared as an integer
      if @invoice.update(status: 1)  # Change status to "paid"
        flash[:success] = "Invoice marked as paid successfully."
      else
        flash[:error] = "Something went wrong. Please try again."
      end
    else
      flash[:alert] = "Invoice is already paid."
    end
  
    redirect_to invoice_path(@invoice) # ✅ Redirects to the same invoice page
  end
  

  # def mark_as_paid
  #   @invoice = Invoice.find(params[:id])   # Find the invoice
    
  #   if @invoice.status == "pending"
  #     if @invoice.update(status: "completed")
  #       flash[:success] = "Invoice marked as completed successfully."
  #     else
  #       flash[:error] = "Something went wrong. Please try again."
  #     end
  #   else
  #     flash[:alert] = "Invoice is already completed."
  #   end
  
  #   redirect_to invoice_path(@invoice) # ✅ Redirects to /invoices/:id
  # end
  
  # def mark_as_paid
  #   if @invoice.status == "pending"
  #     if @invoice.update(status: "completed")
  #       flash[:success] = "Invoice marked as completed successfully."
  #     else
  #       flash[:error] = "Something went wrong. Please try again."
  #     end
  #   else
  #     flash[:alert] = "Invoice is already completed."
  #   end
  #   redirect_to invoice_path(@invoice) # ✅ Redirects to /invoices/:id
  # end
  
  # def mark_as_paid
  #   @invoice = Invoice.find(params[:id])   # Find the invoice
  #   @contract = @invoice.contract          # Get the related contract
  
  #   if @invoice.status == "pending"
  #     @invoice.update(status: "completed")
  #     flash[:success] = "Invoice marked as completed successfully."
  #   else
  #     flash[:error] = "Invoice is already completed."
  #   end
  #   redirect_to contract_path(@contract, @invoice)
  # end

  private

  def set_contract
    @contract = Contract.find(params[:contract_id]) if params[:contract_id]
  end
  # def set_contract
  #   @contract = Contract.find_by(id: params[:contract_id])
  #   unless @contract
  #     redirect_to contracts_path, alert: "Contract not found."
  #   end
  # end

  def set_invoice
    @invoice = Invoice.find_by(id: params[:id])
    unless @invoice
      redirect_to contracts_path, alert: "Invoice not found."
    end
  end

  def invoice_params
    params.require(:invoice).permit(:amount, :due_date, :status, :contract_id)
  end
end














# -----------------------------------------------------------------------------------------------------------------------------------




# class InvoicesController < ApplicationController
#   before_action :set_contract,only: [:new, :create]
#   before_action :set_invoice, only: [:update_status]

#   def new
#     if @contract.status != "active"
#       redirect_to contracts_path, alert: "You can only add invoices to active contracts."
#     end
#     @invoice = @contract.invoices.new
#     # @invoice = @contract.invoices.build
#   end

#   def create
#     @contract = Contract.find(params[:contract_id])
#     @invoice = @contract.invoices.new(invoice_params)
  
#     if @invoice.save
#       redirect_to contract_path(@contract), notice: "Invoice created successfully."
#     else
#       flash.now[:alert] = "Failed to create invoice. Please fix the errors."
#       render :new, status: :unprocessable_entity
#     end
#   end

#   def update_status
#     if @invoice.update(status: "completed")
#       check_contract_status
#       redirect_to contract_path(@contract), notice: "Invoice marked as completed."
#     else
#       redirect_to contract_path(@contract), alert: "Failed to update invoice status."
#     end
#   end

#   # def create
#   #   # @contract = Contract.find(params[:contract_id])
#   #   @invoice = @contract.invoices.new(invoice_params)
    
#   #   if @contract.status != "active"
#   #     redirect_to contracts_path, alert: "You can only add invoices to active contracts."
#   #     return
#   #   end

#   #   if @invoice.save
#   #     @contract.update_status_if_fully_paid  # Check if contract should be marked as completed
#   #     redirect_to contract_path(@contract), notice: "Invoice created successfully."
#   #   else
#   #     render :new
#   #   end
#   #   # @invoice = @contract.invoices.build(invoice_params)
    
#   #   # if @invoice.save
#   #   #   redirect_to @contract, notice: "Invoice successfully created."
#   #   # else
#   #   #   render :new, status: :unprocessable_entity
#   #   # end
#   # end

#   private

#   def set_contract
#     @contract = Contract.find(params[:contract_id])
#   end

#   def set_invoice
#     @invoice = @contract.invoices.find(params[:id])
#   end

#   def invoice_params
#     params.require(:invoice).permit(:amount, :due_date, :status)
#   end

#   def check_contract_status
#     if @contract.invoices.all? { |invoice| invoice.status == "completed" }
#       @contract.update(status: "completed")
#     end
#   end
# end









# -------------------------------------------------------------------------------------------------------





# class InvoicesController < ApplicationController
#   # before_action :set_contract, only: [:index, :new, :create]
#   before_action :set_contract, only: [:create, :show, :edit, :update, :destroy]
#   before_action :set_invoice, only: [:show, :edit, :update, :destroy, :mark_as_paid]

#   # ✅ List all invoices (If accessed independently) or invoices under a contract
#   def index
#     if params[:contract_id]  # If nested under a contract
#     if @contract 
#       @invoices = @contract.invoices.order(created_at: :desc).page(params[:page]).per(5)
#     else  # If accessed directly (e.g., /invoices)
#       @invoices = Invoice.includes(:contract).order(created_at: :desc).page(params[:page]).per(5)
#     end
#   end

#   # ✅ Show a single invoice
#   def show
#     @contract = @invoice.contract
#   end

#   # ✅ Render form for new invoice (Only under a contract)
#   def new
#     if @contract.status != "active"
#       redirect_to contracts_path, alert: "Invoices can only be created for active contracts."
#       return
#     end
#     @invoice = @contract.invoices.new
#   end

#   # ✅ Create a new invoice (Only under a contract)
#   def create
#     @invoice = @contract.invoices.new(invoice_params)

#     if @contract.status != "active"
#       redirect_to contracts_path, alert: "Invoices can only be created for active contracts."
#       return
#     end

#     if @invoice.save
#       @contract.update_status_if_fully_paid
#       redirect_to contract_path(@contract), notice: "Invoice created successfully."
#     else
#       flash.now[:alert] = "Failed to create invoice. Please fix the errors."
#       render :new, status: :unprocessable_entity
#     end
#   end

#   # ✅ Render form for editing an invoice
#   def edit
#   end

#   # ✅ Update invoice details
#   def update
#     if @invoice.update(invoice_params)
#       redirect_to invoices_path, notice: "Invoice updated successfully."
#     else
#       render :edit, status: :unprocessable_entity
#     end
#   end

#   # ✅ Delete an invoice
#   def destroy
#     @invoice.destroy
#     redirect_to invoices_path, notice: "Invoice deleted successfully."
#   end

#   # ✅ Mark invoice as paid
#   def mark_as_paid
#     if @invoice.status == "pending"
#       @invoice.update(status: "completed")
#       flash[:success] = "Invoice marked as completed successfully."
#     else
#       flash[:error] = "Invoice is already completed."
#     end
#     redirect_to request.referrer || invoices_path
#   end

#   private

#   # def set_contract
#   #   # @contract = Contract.find(params[:contract_id]) if params[:contract_id]
#   #   @contract = Contract.find_by(id: params[:contract_id]) if params[:contract_id].present?
#   # end

#   def set_contract
#     @contract = Contract.find(params[:contract_id])
#   rescue ActiveRecord::RecordNotFound
#     flash[:alert] = "Contract not found."
#     redirect_to contracts_path
#   end

#   def set_invoice
#     @invoice = Invoice.find(params[:id])
#   end

#   def invoice_params
#     params.require(:invoice).permit(:amount, :due_date, :status, :contract_id)
#   end
# end

# end



# ---------------------------------------------------------------------------------------------------------------------






# class InvoicesController < ApplicationController
#   before_action :set_contract, only: [ :new, :create]
#   # before_action :set_invoice, only: [:update_status]
#   before_action :set_invoice, only: [:show, :edit, :mark_as_paid]

#   # def new
#   #   @invoice = @contract.invoices.build
#   # end


#   def index
#     if @contract 
#       @invoices = @contract.invoices.order(created_at: :desc).page(params[:page]).per(5)
#     else  # If accessed directly (e.g., /invoices)
#       @invoices = Invoice.includes(:contract).order(created_at: :desc).page(params[:page]).per(5)
#     end
#   end

#   def new
#     @contract = Contract.find_by(id: params[:contract_id])

#     if @contract.nil?
#       redirect_to contracts_path, alert: "Contract not found." and return
#     end

#     if @contract.status != "active"
#       redirect_to contracts_path, alert: "Invoices can only be created for active contracts."
#     end
#     @invoice = @contract.invoices.new
#   end


#   # def create
#   #   @invoice = @contract.invoices.build(invoice_params)
    
#   #   if @invoice.save
#   #     redirect_to @contract, notice: "Invoice successfully created."
#   #   else
#   #     render :new, status: :unprocessable_entity
#   #   end
#   # end

#   def create
#     @invoice = @contract.invoices.new(invoice_params)

#     # Restrict invoice creation for inactive contracts
#     # if @contract.status != "active"
#       redirect_to contracts_path, alert: "Invoices can only be created for active contracts."
#       return
#     # end

#     if @invoice.save
#       @contract.update_status_if_fully_paid  # Check if contract should be marked as completed
#       redirect_to contract_path(@contract), notice: "Invoice created successfully."
#     else
#       flash.now[:alert] = "Failed to create invoice. Please fix the errors."
#       render :new, status: :unprocessable_entity
#     end
#   end

#   def show
#     @contract = Contract.find(params[:contract_id])
#     @invoice = @contract.invoices.find(params[:id])
#   end

#   def update_status
#     if @invoice.update(status: "completed")
#       check_contract_status
#       redirect_to contract_path(@contract), notice: "Invoice marked as completed."
#     else
#       redirect_to contract_path(@contract), alert: "Failed to update invoice status."
#     end
#   end

#   def mark_as_paid
#     if @invoice.status == "pending"
#       @invoice.update(status: "completed")
#       # check_contract_status
#       flash[:success] = "Invoice marked as completed successfully."
#     else
#       flash[:error] = "Invoice is already completed."
#     end
#     redirect_to contract_invoice_path(@invoice.contract, @invoice)
#   end
  

#   private

#   # def set_contract
#   #   @contract = Contract.find(params[:contract_id])
#   # end

#   def set_contract
#     if params[:contract_id].present?
#       @contract = Contract.find(params[:contract_id])
#     else
#       redirect_to contracts_path, alert: "Contract not found"
#     end
#   end

#   def invoice_params
#     params.require(:invoice).permit(:amount, :due_date, :status)
#   end

#   def set_invoice
#     # @invoice = @contract.invoices.find(params[:id])
#     @invoice = Invoice.find(params[:id])
#   end

#   def check_contract_status
#     if @contract.invoices.all? { |invoice| invoice.status == "completed" }
#       @contract.update(status: "completed")
#     end
#   end
# end
