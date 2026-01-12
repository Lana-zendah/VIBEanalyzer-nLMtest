class Message < ApplicationRecord
  belongs_to :project

  validates :role, inclusion: { in: %w[user assistant] }
  validates :content, presence: true
end
