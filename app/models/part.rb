class Part < ApplicationRecord
  belongs_to :product
  has_many :options, dependent: :destroy

  validates :name, presence: true
  validates :required, inclusion: { in: [true, false] }

  # Parts must have a unique name within a product
  validates :name, uniqueness: { scope: :product_id }
end