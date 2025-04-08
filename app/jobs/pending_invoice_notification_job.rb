class PendingInvoiceNotificationJob < ApplicationJob
  queue_as :default

  PENDING_STATUS = 0

  def perform
    pending_invoices = Invoice.includes(:contract).where(status: PENDING_STATUS)
                              .where("due_date = ?", Date.today + 2.days)

    Rails.logger.info "Total pending invoices found: #{pending_invoices.count}"

    pending_invoices.group_by { |invoice| invoice.contract.user }.each do |user, invoices|
      if user.present? && user.role == "Sales"
        InvoiceMailer.pending_invoice_notification(user, invoices).deliver_now
        Rails.logger.info "Sent pending invoice notification to #{user.email}"
      end
    end
  end
end
