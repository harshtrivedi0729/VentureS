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
      can :create, Form
      can :read, Form, status: "approved"
      # can :submit_form, Form, status: "approved"  # Allow Sales Head to submit forms

    elsif user.sales?
      can :read, Contract
      # can :read, Invoice   
      can :read, Invoice do |invoice|
        user.role != "Sales" || invoice.contract.user_id == user.id
      end
      can :read, Form, status: "approved"
      can :submit_form, Form, status: "approved"
    end
  end
end