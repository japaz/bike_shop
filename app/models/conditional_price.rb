class ConditionalPrice < ApplicationRecord
  belongs_to :option
  belongs_to :conditional_option, class_name: 'Option'

  validates :override_price, presence: true, numericality: { greater_than_or_equal_to: 0 }
end