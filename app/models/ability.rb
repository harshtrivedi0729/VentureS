class Ability
  include CanCan::Ability

  def initialize(user)
    return unless user.present?  

    if user.accountant?
      can :manage, :all  
      can :approve, Form, status: "pending"

    elsif user.sales_head?
      can :read, Contract
      can :manage, Invoice
      can :create, Form
      can :read, Form, status: "approved"

    elsif user.sales?
      can :read, Contract
      can :read, Invoice do |invoice|
        user.role != "Sales" || invoice.contract.user_id == user.id
      end
      can :read, Form, status: "approved"
      can :submit_form, Form, status: "approved"
    end
  end
end