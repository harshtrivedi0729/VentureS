namespace :form_reminders do
  desc "Send form fill reminders to Sales users"
  task send: :environment do
    daily_forms = Form.where(form_type: "Daily")
    weekly_forms = Form.where(form_type: "Weekly")
    monthly_forms = Form.where(form_type: "Monthly")

    [daily_forms, weekly_forms, monthly_forms].each do |forms|
      forms.includes(:contract).each do |form|
        user = form.contract&.user
        next unless user&.role == "Sales"

        puts "Sending reminder to #{user.email} for #{form.title} (#{form.form_type})" 
        FormReminderMailer.with(user: user, form: form).reminder_email.deliver_now
      end
    end
  end
end
