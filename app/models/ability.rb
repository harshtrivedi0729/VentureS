class Ability
  include CanCan::Ability

  def initialize(user)
    return unless user.present?  # If no user is logged in, deny access

    if user.accountant?
      can :manage, :all  # Super Admin can manage everything
      can :approve, Form, status: "pending"

    elsif user.sales_head?
      can :read, Contract
      can :manage, Invoice
      can :manage, Form

    elsif user.sales?
      can :read, Contract  # Sales can only view contracts
      can :read, Invoice   # Sales can only view invoices
      can :read, Form, status: "approved"
      can :fill_feedback, Form, status: "approved"
    end
    can :manage, Form if user.role == "Accountant" || user.role == "Sales-Head"
    can :read, Form if user.role == "Sales"
  end
end




















# class Ability
#   include CanCan::Ability

#   def initialize(user)
#     user ||= User.new  # Guest user

#     if user.accountant?
#       can :manage, :all  # Super Admin can manage everything

#     elsif user.sales_head?
#       Array(user.permissions).each do |perm|
#         next unless perm.is_a?(String) # Ensure it's a valid string

#         resource, action = perm.split('_')  # Example: "contract_create"
#         next unless resource && action # Skip invalid data

#         model_class = resource.singularize.classify.safe_constantize
#         can action.to_sym, model_class if model_class
#       end
#     end


#     elsif user.sales?
#       can :read, Contract  # Sales can only view contracts
#       can :read, Invoice   # Sales can only view invoices
#     end
#   end
# end







































# class Ability
#   include CanCan::Ability

#   def initialize(user)
#     user ||= User.new  # Guest user

#     if user.accountant?
#       can :manage, :all  # Super Admin can manage everything

#     elsif user.sales_head?
#       # Debugging: Print permissions to check format
#       puts "User Permissions: #{user.permissions.inspect}"

#       user.permissions.each do |perm|
#         resource, action = perm.strip.downcase.split('_')  # Example: "contract_create"

#         # Ensure the resource is valid and prevent crashes
#         valid_resources = %w[contract invoice] # Only allow known models
#         if valid_resources.include?(resource)
#           puts "Assigning permission: #{action} on #{resource}"  # Debugging log
#           can action.to_sym, resource.classify.constantize
#         else
#           puts "⚠️ Invalid resource detected: #{resource}"
#         end
#       end

#     elsif user.sales?
#       can :read, Contract  # Sales can only view contracts
#       can :read, Invoice   # Sales can only view invoices
#     end
#   end
# end





























# class Ability
#   include CanCan::Ability

#   def initialize(user)
#     user ||= User.new  # Guest user

#     if user.accountant?
#       can :manage, :all  # Super Admin can manage everything

#     elsif user.sales_head?
#       # Sales-Head permissions will be dynamically assigned by Super Admin
#       # Assuming permissions are stored in a `permissions` field as an array

#       user.permissions.each do |perm|
#         resource, action = perm.split('_')  # Example: "contract_create"
#         can action.to_sym, resource.classify.constantize
#       end

#     elsif user.sales?
#       can :read, Contract  # Sales can only view contracts
#       can :read, Invoice   # Sales can only view invoices
#     end
#   end
# end
















# # frozen_string_literal: true

# class Ability
#   include CanCan::Ability

#   def initialize(user)
#     # Define abilities for the user here. For example:
#     #
#     #   return unless user.present?
#     #   can :read, :all
#     #   return unless user.admin?
#     #   can :manage, :all
#     #
#     # The first argument to `can` is the action you are giving the user
#     # permission to do.
#     # If you pass :manage it will apply to every action. Other common actions
#     # here are :read, :create, :update and :destroy.
#     #
#     # The second argument is the resource the user can perform the action on.
#     # If you pass :all it will apply to every resource. Otherwise pass a Ruby
#     # class of the resource.
#     #
#     # The third argument is an optional hash of conditions to further filter the
#     # objects.
#     # For example, here the user can only update published articles.
#     #
#     #   can :update, Article, published: true
#     #
#     # See the wiki for details:
#     # https://github.com/CanCanCommunity/cancancan/blob/develop/docs/define_check_abilities.md


#     user ||= User.new # Guest user

#     if user.super_admin?
#       can :manage, :all # Super Admin has full access
#     elsif user.sales_head?
#       can :read, Contract
#       can :manage, Invoice
#     elsif user.sales?
#       can :read, Invoice
#       can :create, Contract
#     else
#       can :read, :public_resources # Guests can read public resources
#     end

#   end
# end
