class PendingInvoiceNotificationJob < ApplicationJob
  queue_as :default

  PENDING_STATUS = 0  # Change this to match the integer value

  def perform
    pending_invoices = Invoice.where(status: PENDING_STATUS).where("due_date = ?", Date.today + 2.days)

    Rails.logger.info "Total pending invoices found: #{pending_invoices.count}"

    if pending_invoices.any?
      sales_users = User.where(role: "Sales")
      sales_users.each do |user|
          InvoiceMailer.pending_invoice_notification(user, pending_invoices).deliver_now
      end
    end
  end
end
