class ContractMailer < ApplicationMailer
  default from: 'harshtrivedi07@gmail.com'

  def expiring_contract_notification(user, contract)
    @user = user
    @contract = contract
    mail(to: @user.email, subject: "Contract Expiry Notice: #{contract.client_name}")
  end
end
