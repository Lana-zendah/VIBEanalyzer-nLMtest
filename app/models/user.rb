class User < ApplicationRecord
  # Associations
  has_many :projects, dependent: :destroy

  # Validations
  validates :firebase_uid, presence: true, uniqueness: true
  validates :email, presence: true, uniqueness: true
  
  # Basic username validation if needed, but requirements were strict on schema primarily
  validates :username, length: { maximum: 50 }, allow_nil: true
end
