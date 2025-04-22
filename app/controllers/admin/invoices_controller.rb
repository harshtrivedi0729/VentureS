class Admin::InvoicesController < Admin::BaseAdminController
  include InvoiceConcern
  load_and_authorize_resource  
  before_action :ensure_user_authorized_for_invoice!, only: [:show, :edit, :update, :destroy, :mark_as_paid]
  before_action :set_invoice, only: [:update]

  def index
    if params[:contract_id].present?
      @contract = Contract.find_by(id: params[:contract_id])
  
      if @contract.nil?
        flash[:alert] = "Contract not found."
        redirect_to admin_contracts_path and return
      end
      if current_user.role.to_s == "Sales" && @contract.user_id != current_user.id
        flash[:alert] = t('invoice.not_authorized')
        redirect_to admin_contracts_path and return
      end
      @invoices = @contract.invoices.order(created_at: :desc)
    else
      if current_user.role.to_s == "Sales"
        @invoices = Invoice.joins(:contract).where(contracts: { user_id: current_user.id }).order(created_at: :desc)
      else
        @invoices = Invoice.includes(:contract).order(created_at: :desc)
      end
    end
  end
  def new
    if params[:contract_id].present?
      @contract = Contract.find_by(id: params[:contract_id])
      @invoice = @contract.invoices.new
    else
      @invoice = Invoice.new
      @contract = nil 
    end
  end
  def show
    return unless @invoice
    if current_user.role == "Sales" && @invoice.contract.user_id != current_user.id
      flash[:alert] = t('invoice.not_authorized')
      redirect_to admin_invoices_path(locale: I18n.locale) and return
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
      @contract = @invoice.contract
      render :new, status: :unprocessable_entity
    end
  end
  def edit
    @contract = @invoice.contract
  end
  def update
    if @invoice.status == 1  
      flash[:notice] = t('invoices.cannot_update_paid')
      return render :edit
    end
    updated_params = invoice_params.dup
    if updated_params[:status] == "paid" || updated_params[:status] == 1
      updated_params[:status] = 1
      unless @invoice.status == 1
        @contract.update(remaining_amount: @contract.remaining_amount - @invoice.amount)
      end
    end
    if @contract.start_date.present? && @contract.end_date.present?
      if @invoice.due_date < @contract.start_date || @invoice.due_date > @contract.end_date
        @invoice.errors.add(:due_date, t('invoices.due_date_within_contract_period'))
        return render :edit, status: :unprocessable_entity
      elsif @invoice.update(updated_params)
        redirect_to admin_contract_path(@contract), notice: t('invoices.updated_successfully')
      else
        @invoice.errors.add(:due_date, t('invoices.due_date_missing_contract_dates'))
        return render :edit, status: :unprocessable_entity
      end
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
      redirect_to request.referer || admin_contract_path(@contract), notice: t('invoices.deleted_successfully')
    else
      redirect_to request.referer || admin_contract_path(@contract), alert: t('invoices.delete_failed')
    end
  end
  def mark_as_paid
    @invoice = Invoice.find(params[:id])
    if @invoice.status.to_i == 0
      if @invoice.update(status: 1)
        flash[:success] = t('invoices.marked_as_paid')
      else
        flash[:error] = t('invoices.something_went_wrong')
      end
    else
      flash[:alert] = t('invoices.already_paid')
    end
    redirect_to admin_invoice_path(@invoice)
  end
  def ensure_user_authorized_for_invoice!
    return unless current_user.role == "Sales"
    invoice = Invoice.find(params[:id])
    unless invoice.contract.user_id == current_user.id
      flash[:alert] = t('invoices.not_authorized')
      redirect_to admin_invoices_path
    end
  end
  def set_invoice
    @contract = @invoice.contract
  end
end