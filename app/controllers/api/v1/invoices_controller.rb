class Api::V1::InvoicesController < ApplicationController
  before_action :authenticate_user!  # Use Devise or your auth logic

  def index
    if current_user.role == "Sales"
      @invoices = Invoice.joins(:contract).where(contracts: { user_id: current_user.id })
    else
      @invoices = Invoice.all.includes(:contract)
    end

    render json: @invoices.as_json(
      only: [:id, :amount, :status, :due_date, :created_at],
      include: {
        contract: {
          only: [:id, :title, :start_date, :end_date]
        }
      }
    )
  end
end
