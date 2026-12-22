class Snippet < ActiveRecord::Base
  include UserActionStamps

  # Default Order
  default_scope { order(:name) }

  # Associations
  belongs_to :created_by, class_name: "User", optional: true
  belongs_to :updated_by, class_name: "User", optional: true

  # Validations
  validates :name, presence: true, length: { maximum: 100 }, format: { with: /\A\S*\z/ }, uniqueness: true
  validates :filter_id, length: { maximum: 25 }, allow_nil: true

  object_id_attr :filter, TextFilter

  after_initialize do
    self.filter_id ||= Radiant::Config["defaults.snippet.filter"] if new_record?
  end
end
