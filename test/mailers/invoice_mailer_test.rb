require "test_helper"

class InvoiceMailerTest < ActionMailer::TestCase
  test "pending_invoice_notification" do
    mail = InvoiceMailer.pending_invoice_notification
    assert_equal "Pending invoice notification", mail.subject
    assert_equal [ "to@example.org" ], mail.to
    assert_equal [ "from@example.com" ], mail.from
    assert_match "Hi", mail.body.encoded
  end
end
