namespace :invoices do
  desc "Notify Sales about Prnding invoices"
  task notify_user: :environment do
    PendingInvoiceNotificationJob.perform_later
  end
end


