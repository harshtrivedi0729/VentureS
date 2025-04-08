class Api::V1::FormsController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :authenticate_user!
  before_action :set_form, only: [:show, :submit]

  def index
    contract_ids = current_user.contracts.pluck(:id)
    @forms = Form.where(status: 'approved', contract_id: contract_ids)
    render json: @forms, status: :ok
  end

  def show
    if @form.contract.user_id == current_user.id
      render json: @form, include: { questions: { include: :options } }, status: :ok
    else
      render json: { error: "Not authorized to view this form." }, status: :unauthorized
    end
  end

  def submit
    unless @form.contract.user_id == current_user.id
      return render json: { error: "Not authorized to submit this form." }, status: :unauthorized
    end

    service = FormService.new(@form, current_user, params)
    if service.submit
      render json: { message: "Form submitted successfully." }, status: :ok
    else
      render json: { errors: service.errors }, status: :unprocessable_entity
    end
  end

  private

  def set_form
    @form = Form.find(params[:id])
  end
end

