class ContractExpiryNotificationJob < ApplicationJob
  queue_as :default

  def perform
    expiring_contracts = Contract.where("end_date = ?", Date.today + 7.days)

    if expiring_contracts.exists?
      expiring_contracts.each do |contract|
        contract_holder = contract.user
        if contract_holder.present?
          ContractMailer.expiring_contract_notification(contract_holder, contract).deliver_later
        end
      end
      Rails.logger.info "Notifications sent successfully."
    else
      Rails.logger.info "No contracts expiring in 7 days."
    end
  end
end
