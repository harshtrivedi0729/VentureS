class FormReminderMailer < ApplicationMailer
  default from: 'harshtrivedi07@gmail.com'

  def reminder_email(user, form)
    @user = user
    @form = form
    mail(to: @user.email, subject: "Reminder to Fill Out Form: #{@form.title}")
  end
end
