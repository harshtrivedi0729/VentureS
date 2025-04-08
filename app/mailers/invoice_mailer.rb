class InvoiceMailer < ApplicationMailer
  def pending_invoice_notification(user, invoices)
    @user = user
    @invoices = invoices
    mail(to: @user.email, subject: "Reminder: Pending Invoices Due Soon")
  end
end
