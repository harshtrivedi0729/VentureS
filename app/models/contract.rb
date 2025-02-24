class Contract < ApplicationRecord
  def self.ransackable_attributes(auth_object = nil)
    ["amount", "created_at", "description", "id", "title", "updated_at", "client_name"]
  end
end
