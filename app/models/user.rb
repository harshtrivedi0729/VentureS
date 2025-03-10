

class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  STATUSES = ["pending", "approved", "rejected"].freeze
  ROLES = ["Accountant", "Sales-Head", "Sales"].freeze

  validates :role, presence: true, inclusion: { in: ROLES, message: "Invalid role selected" }
  validates :status, inclusion: { in: STATUSES, message: "Invalid status" }
  validates :name, presence: true, length: { minimum: 3, maximum: 50 }
  validates :password, 
            format: { 
              with: /\A(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}\z/, 
              message: "must be at least 8 characters long and include at least one uppercase letter, one lowercase letter, one number, and one special character (@$!%*?&)"
            }, if: -> { password.present? }

  before_create :generate_otp
  after_initialize :set_default_status, if: :new_record?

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

  def authenticate_otp(otp_code)
    return false if otp_code.blank? || otp_sent_at < 10.minutes.ago
    otp_code == self.otp_code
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


































# class User < ApplicationRecord
#   # Include default devise modules. Others available are:
#   # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
#   devise :database_authenticatable, :registerable,
#          :recoverable, :rememberable, :validatable

#   # Define allowed statuses
#   STATUSES = ["pending", "approved", "rejected"].freeze
#   ROLES = ["Super-Admin","Sales-Head", "Sales"].freeze

#   # validates :role, presence: true, inclusion: { in: ROLES, message: "Invalid role selected" }
#   # validates :role, inclusion: { in: %w[Sales-Head Sales], message: 'Invalid role selected' }
#   validates :role, presence: true, inclusion: { in: ROLES, message: "Invalid role selected" }

#   validates :status, inclusion: { in: STATUSES, message: 'Invalid status' }
#   validates :name, presence: true, length: { minimum: 3, maximum: 50 }
#   validates :password, 
#   format: { 
#     with: /\A(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}\z/, 
#     message: "must be at least 8 characters long and include at least one uppercase letter, one lowercase letter, one number, and one special character (@$!%*?&)"
#   }, if: -> { password.present? }
#   # validates :email, presence: true, length: { maximum: 255 },
#   # format: { with: URI::MailTo::EMAIL_REGEXP },
#   # uniqueness: { case_sensitive: false }
#   # validates :password, presence: true, length: { within: 8..40 }, confirmation: true
#   # has_secure_password
#   # validate :password_complexity

#   before_create :generate_otp
#   after_initialize :set_default_status, if: :new_record?

#   def set_default_status
#     self.status ||= "pending"
#   end

#   def generate_otp
#     self.otp_code = rand(100000..999999).to_s
#     self.otp_sent_at = Time.current
#   end

#   # def otp_valid?
#   #   otp_sent_at && otp_sent_at > 10.minutes.ago
#   # end

#   # Generate a new OTP and store its timestamp
#   # def generate_otp
#   #   self.otp_code = ROTP::TOTP.new(otp_secret).now
#   #   self.otp_sent_at = Time.current
#   # end

#   # Verify the provided OTP code
#   def authenticate_otp(otp_code)
#     return false if otp_code.blank? || otp_sent_at < 10.minutes.ago

#     #  ROTP::TOTP.new(otp_secret).verify(otp_code, drift_behind: 15)
#     return otp_code==self.otp_code

#   end

#   private

#   # Generate a unique secret for OTP
#   def otp_secret
#     self[:otp_secret] ||= ROTP::Base32.random_base32
#   end


#   def password_complexity
#     return if password.blank? || password.match?(/\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{12,}\z/)

#     errors.add :password, 'must include at least one lowercase letter, one uppercase letter, one digit, and be at least 12 characters long.'
#   end


# end

