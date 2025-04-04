namespace :contracts do
  desc "Notify Sales about contracts nearing expiry"
  task notify_expiry: :environment do
    ContractExpiryNotificationJob.perform_later
  end
end


