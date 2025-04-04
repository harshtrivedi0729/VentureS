# Preview all emails at http://localhost:3000/rails/mailers/invoice_mailer
class InvoiceMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/invoice_mailer/pending_invoice_notification
  def pending_invoice_notification
    InvoiceMailer.pending_invoice_notification
  end
end
