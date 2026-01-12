class Project < ApplicationRecord
  # Associations
  # Assuming User model will be identified by firebase_uid string. 
  # If User model exists,: belongs_to :user, primary_key: :firebase_uid, foreign_key: :user_id
  # For now, we treat user_id as the identifier.
  
  has_many :messages, dependent: :destroy
  has_many :reports, dependent: :destroy
  has_one :active_dataset, class_name: 'Dataset', foreign_key: 'id', primary_key: 'active_dataset_id'

  # Validations
  validates :user_id, presence: true
  validates :name, presence: true, uniqueness: { scope: :user_id }

  # Callbacks
  before_validation :set_default_name, on: :create
  before_save :touch_last_updated_at
  before_validation :resolve_name_conflict, if: :name_changed?

  # Requirements: "Ensure timestamps are stored in UTC but include a method to return the last_updated_at formatted for the user's local PC time"
  # Note: Server-side code typically doesn't know "User's Local PC Time" without an input offset.
  # However, consistent with the prompt, we provide a formatter. 
  # Since we can't know the timezone, we might return an ISO string or a standard format.
  # The prompt specifically asked for "YYYY-MM-DD at HH:MM AM/PM". 
  def user_pc_time
    # Returning the UTC time formatted as requested. 
    # Frontend handled conversion is standard, but we follow spec:
    last_updated_at&.strftime("%Y-%m-%d at %I:%M %p")
  end

  private

  # FR-002: Recursive Project Naming (Gap-Fill)
  def set_default_name
    return if name.present?

    # Find existing "New Project X" names
    # Using regex in SQL or fetching and processing. Fetching is safer for DB independence if volume is low per user.
    # Pattern: 'New Project %'
    existing_names = Project.where(user_id: user_id)
                            .where("name LIKE ?", "New Project %")
                            .pluck(:name)

    # Extract integers. "New Project 1" -> 1. 
    existing_numbers = existing_names.map do |n|
      match = n.match(/New Project (\d+)$/)
      match ? match[1].to_i : nil
    end.compact.uniq.sort

    # Find gap
    gap = 1
    existing_numbers.each do |num|
      break if num > gap
      gap += 1 if num == gap
    end

    self.name = "New Project #{gap}"
  end

  # Naming Conflict Rule: Append unique suffix on manual rename collision
  def resolve_name_conflict
    return unless name.present?
    
    # Check if the name exists for this user (excluding self)
    base_name = name
    counter = 1
    
    # Loop until unique
    while Project.where(user_id: user_id, name: self.name).where.not(id: id).exists?
      # If we are colliding, check if it's the " (N)" pattern already
      # Logic: just append (N) to the ORIGINAL base if we are looping, or increment?
      # Simplest robust valid conflict resolution:
      # If "My Proj" exists -> "My Proj (1)"
      # If "My Proj (1)" exists -> "My Proj (2)"
      
      # Reset to base checking
      if base_name.match?(/ \(\d+\)$/)
         # If base has suffix, maybe strip it? Or just append?
         # Spec says: "append a unique suffix (e.g., 'New Project 2 (1)')"
         # We will strictly append (counter) or increment if header already has it?
         # "New Project 2 (1)" implies strict appending.
      end

      self.name = "#{base_name} (#{counter})"
      counter += 1
    end
  end

  def touch_last_updated_at
    self.last_updated_at = Time.current
  end
end
