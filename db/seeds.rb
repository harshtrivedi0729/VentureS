# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end


# unless User.exists?(role: "Super-Admin")
#   super_admin = User.create!(
#     name: "Harsh Trivedi",
#     email: "harshtrivedi29@gmail.com",
#     password: "Harsh@123",
#     password_confirmation: "Harsh@123",
#     role: "Super-Admin",
#     status: "approved"
#   )

#   puts "Super Admin created successfully! 🎉"
#   puts "Email: #{super_admin.email}"
#   puts "Password: Harsh@123"
# else
#   puts "Super Admin already exists!"
# end


unless User.exists?(role: "Accountant")
  super_admin = User.create!(
    name: "Harsh Trivedi San",
    email: "harshtrivedi07@gmail.com",
    password: "Harsh@123",
    password_confirmation: "Harsh@123",
    role: "Accountant",
    status: "approved"
  )

  puts "Super Admin created successfully! 🎉"
  puts "Email: #{super_admin.email}"
  puts "Password: Harsh@123"
else
  puts "Super Admin already exists!"
end
