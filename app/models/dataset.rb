class Dataset < ApplicationRecord
  belongs_to :project

  validates :filename, presence: true
  validates :firebase_url, presence: true
end
