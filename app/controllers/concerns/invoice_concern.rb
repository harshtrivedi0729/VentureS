module InvoiceConcern
  extend ActiveSupport::Concern

  included do
    before_action :set_contract, only: [:index, :new, :create]
    before_action :set_invoice, only: [:show, :edit, :update, :destroy, :mark_as_paid]
  end

  private

  def set_contract
    # @contract = Contract.find(params[:contract_id]) if params[:contract_id]

    # RSpec Change
    @contract = Contract.find_by(id: params[:contract_id]) if params[:contract_id]

  end

  # def set_invoice
  #   @invoice = Invoice.find_by(id: params[:id])
  #   unless @invoice
  #     redirect_to admin_contracts_path, alert: "Invoice not found."
  #   end
  # end

  # RSpec Changes
  def set_invoice
    @invoice = Invoice.find_by(id: params[:id])
    unless @invoice
      redirect_to admin_contracts_path, alert: "Invoice not found." and return
    end
  
    @contract = @invoice.contract
  end
  

  
  def invoice_params
    params.require(:invoice).permit(:amount, :due_date, :status, :contract_id)
  end
end
