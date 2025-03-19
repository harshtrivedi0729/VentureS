class Admin::InvoicesController < ApplicationController
  load_and_authorize_resource  # Automatically applies authorization
  before_action :set_contract, only: [ :index, :new, :create ]
  before_action :set_invoice, only: [ :show, :edit, :update, :destroy, :mark_as_paid ]

  # List all invoices (Under a contract or all invoices)
  def index
    if params[:contract_id].present?  # Check if a specific contract is provided
      @contract = Contract.find_by(id: params[:contract_id])  # Use find_by to avoid errors
      if @contract
        # @invoices = @contract.invoices.order(created_at: :desc).page(params[:page]).per(5)
        @invoices = @contract.invoices.order(created_at: :desc)
      else
        flash[:alert] = "Contract not found."
        redirect_to contracts_path and return
      end
    else  # Show all invoices
      # @invoices = Invoice.includes(:contract).order(created_at: :desc).page(params[:page]).per(5)
      @invoices = Invoice.includes(:contract).order(created_at: :desc)
    end
  end

  #  Show a single invoice
  def show
  end

  # Render form for a new invoice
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

  # Create a new invoice
  def create
    @contract = Contract.find_by(id: params[:invoice][:contract_id])

    if @contract.nil?
      redirect_to admin_contracts_path, alert: "Contract not found."
      return
    end

    if @contract.status != "active"
      redirect_to admin_contracts_path, alert: "Invoices can only be created for active contracts."
      return
    end

    @invoice = @contract.invoices.build(invoice_params)

    if @invoice.save
      redirect_to admin_invoices_path, notice: "Invoice created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  #  Render edit form for an invoice
  def edit
    # @invoice = Invoice.find(params[:id]) # Fetch the invoice
  end

  def update
    @invoice = Invoice.find(params[:id])
    @contract = @invoice.contract  # Ensure @contract is assigned

    updated_params = invoice_params.dup # Duplicate params to modify safely

    # Convert "paid" to 1 before updating and deduct only paid amount
    if updated_params[:status] == "paid"
      updated_params[:status] = 1

      unless @invoice.status == 1 # Deduct amount only if status is changing to paid
        @contract.update(remaining_amount: @contract.remaining_amount - @invoice.amount)
      end
    end

    # Contract date validation
    if @contract.start_date.present? && @contract.end_date.present?
      if @invoice.due_date < @contract.start_date || @invoice.due_date > @contract.end_date
        @invoice.errors.add(:due_date, "must be within the contract period")
        return render :edit, status: :unprocessable_entity
      end
    else
      @invoice.errors.add(:due_date, "cannot be validated because contract dates are missing")
      return render :edit, status: :unprocessable_entity
    end

    if @invoice.update(updated_params)
      redirect_to admin_contract_path(@contract), notice: "Invoice updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  #  Delete an invoice
  def destroy
    @invoice = Invoice.find(params[:id])
    @contract = @invoice.contract

    if @invoice.status != "paid"
      @contract.remaining_amount += @invoice.amount
      @contract.save!
    end

    if @invoice.destroy
      redirect_to request.referer || contract_path(contract), notice: "Invoice deleted successfully."
    else
      redirect_to request.referer || contract_path(contract), alert: "Failed to delete invoice."
    end
  end

  #  Mark invoice as paid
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

    redirect_to admin_invoice_path(@invoice) #  Redirects to the same invoice page
  end

  private

  def set_contract
    @contract = Contract.find(params[:contract_id]) if params[:contract_id]
  end

  def set_invoice
    @invoice = Invoice.find_by(id: params[:id])
    unless @invoice
      redirect_to admin_contracts_path, alert: "Invoice not found."
    end
  end

  def invoice_params
    params.require(:invoice).permit(:amount, :due_date, :status, :contract_id)
  end
end
