class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :forms, foreign_key: :created_by_id, dependent: :destroy
  has_many :contracts, dependent: :destroy

  STATUSES = [ "pending", "approved", "rejected" ].freeze
  ROLES = [ "Accountant", "Sales-Head", "Sales" ].freeze

  validates :role, presence: true, inclusion: { in: ROLES, message: "Invalid role selected" }
  validates :status, inclusion: { in: STATUSES, message: "Invalid status" }
  validates :name, presence: true, length: { minimum: 3, maximum: 50 }
  # validates :phone, presence: true, uniqueness: true, length: { minimum: 10, maximum: 10 }
  validates :phone, presence: true, uniqueness: { case_sensitive: false }, length: { is: 10 }
  validates :company_name, :address, presence: true
  validates :password,
            format: {
              with: /\A(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}\z/,
              message: "must be at least 8 characters long and include at least one uppercase letter, one lowercase letter, one number, and one special character (@$!%*?&)"
            }, if: -> { password.present? }
  
  # validates :image, content_type: ['image/png', 'image/jpg', 'image/jpeg'],size: { less_than: 5.megabytes , message: 'is too large (max is 5MB)' }

  # Method to check roles
  def accountant?
    role == "Accountant"
  end

  def sales_head?
    role == "Sales-Head"
  end

  def sales?
    role == "Sales"
  end


  # Convert permissions to an array
  # def permissions
  #   (read_attribute(:permissions) || "").split(",")
  # end

  # Add a new permission
  # def add_permission(permission)
  #   new_permissions = (permissions + [ permission ]).uniq
  #   update(permissions: new_permissions.join(","))
  # end
  
  # # Remove a permission
  # def remove_permission(permission)
  #   new_permissions = permissions - [ permission ]
  #   update(permissions: new_permissions.join(","))
  # end
  
  # before_create :generate_otp
  after_initialize :set_default_status, if: :new_record?
  has_one_attached :image
  
  

  # Override active_for_authentication?
  def active_for_authentication?
    super && status == "approved"
  end

  # Custom failure message
  def inactive_message
    if status == "pending"
      :not_approved
    elsif status == "rejected"
      :rejected
    else
      super
    end
  end

  def set_default_status
    self.status ||= "pending"
  end

  def generate_otp
    self.otp_code = rand(100000..999999).to_s
    self.otp_sent_at = Time.current
  end

  def authenticate_otp(entered_otp)
    return false if entered_otp.blank? || otp_sent_at.nil? || otp_sent_at < 10.minutes.ago
    entered_otp.strip == otp_code # Ensure no leading/trailing spaces cause mismatches
  end

  private

  def otp_secret
    self[:otp_secret] ||= ROTP::Base32.random_base32
  end

  def password_complexity
    return if password.blank? || password.match?(/\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{12,}\z/)
    errors.add :password, "must include at least one lowercase letter, one uppercase letter, one digit, and be at least 12 characters long."
  end
end
