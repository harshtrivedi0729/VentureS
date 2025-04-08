class Admin::InvoicesController < Admin::BaseAdminController
  include InvoiceConcern
  load_and_authorize_resource  # Automatically applies authorization
  before_action :ensure_user_authorized_for_invoice!, only: [:show, :edit, :update, :destroy, :mark_as_paid]


  # def index
  #   if params[:contract_id].present?  # Check if a specific contract is provided
  #     @contract = Contract.find_by(id: params[:contract_id])  # Use find_by to avoid errors
  #     if @contract
  #       @invoices = @contract.invoices.order(created_at: :desc)
  #     else
  #       flash[:alert] = "Contract not found."
  #       redirect_to contracts_path and return
  #     end
  #   else
  #     @invoices = Invoice.includes(:contract).order(created_at: :desc)
  #   end
  # end

  # def index
  #   if params[:contract_id].present?
  #     @contract = Contract.find_by(id: params[:contract_id])
  
  #     if @contract
  #       if current_user.role == "Sales" && @contract.user_id != current_user.id
  #         flash[:alert] = "You are not authorized to view this contract's invoices."
  #         redirect_to admin_contracts_path and return
  #       end
  
  #       @invoices = @contract.invoices.order(created_at: :desc)
  #     else
  #       flash[:alert] = "Contract not found."
  #       redirect_to admin_contracts_path and return
  #     end
  #   else
  #     if current_user.role == "Sales"
  #       @invoices = Invoice.joins(:contract).where(contracts: { user_id: current_user.id }).order(created_at: :desc)
  #     else
  #       @invoices = Invoice.includes(:contract).order(created_at: :desc)
  #     end
  #   end
  # end




  def index
    if params[:contract_id].present?
      @contract = Contract.find_by(id: params[:contract_id])
  
      if @contract.nil?
        flash[:alert] = "Contract not found."
        redirect_to admin_contracts_path and return
      end
  
      if current_user.role == "Sales" && @contract.user_id != current_user.id
        flash[:alert] = "You are not authorized to view this contract's invoices."
        redirect_to admin_contracts_path and return
      end
  
      @invoices = @contract.invoices.order(created_at: :desc)
    else
      if current_user.role == "Sales"
        @invoices = Invoice.joins(:contract)
                           .where(contracts: { user_id: current_user.id })
                           .order(created_at: :desc)
      else
        @invoices = Invoice.includes(:contract).order(created_at: :desc)
      end
    end
  end
  
  
  # def show
  # end

  def show
    if current_user.role == "Sales" && @invoice.contract.user_id != current_user.id
      flash[:alert] = "You are not authorized to view this invoice."
      redirect_to admin_invoices_path and return
    end
  end
  

  def new
    if params[:contract_id].present?
      @contract = Contract.find(params[:contract_id])
      @invoice = @contract.invoices.new
    else
      @invoice = Invoice.new
    end
  end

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

  def edit; end

  def update
    @invoice = Invoice.find(params[:id])
    @contract = @invoice.contract

    updated_params = invoice_params.dup

    if updated_params[:status] == "paid"
      updated_params[:status] = 1

      unless @invoice.status == 1
        @contract.update(remaining_amount: @contract.remaining_amount - @invoice.amount)
      end
    end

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

  def mark_as_paid
    @invoice = Invoice.find(params[:id])

    if @invoice.status.to_i == 0
      if @invoice.update(status: 1)
        flash[:success] = "Invoice marked as paid successfully."
      else
        flash[:error] = "Something went wrong. Please try again."
      end
    else
      flash[:alert] = "Invoice is already paid."
    end

    redirect_to admin_invoice_path(@invoice)
  end

  def ensure_user_authorized_for_invoice!
    return unless current_user.role == "Sales"
  
    invoice = Invoice.find(params[:id])
    unless invoice.contract.user_id == current_user.id
      flash[:alert] = "You are not authorized to perform this action."
      redirect_to admin_invoices_path
    end
  end
  
end
