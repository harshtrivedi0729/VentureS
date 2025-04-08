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


# class ContractExpiryNotificationJob < ApplicationJob
#   queue_as :default

#   def perform
#     # Get contracts that expire exactly 7 days from today
#     expiring_contracts = Contract.where("end_date = ?", Date.today + 7.days)

#     if expiring_contracts.exists?
#       sales_users = User.all

#       expiring_contracts.each do |contract|
#         sales_users.each do |user|
#           ContractMailer.expiring_contract_notification(user, contract).deliver_later
#         end
#       end
#       Rails.logger.info "Sent notifications for contracts expiring in 7 days."
#     else
#       Rails.logger.info "No contracts expiring in 7 days."
#     end
#   end
# end