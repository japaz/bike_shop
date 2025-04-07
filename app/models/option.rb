class Option < ApplicationRecord
  belongs_to :part
  has_many :cart_item_selections
  has_many :conditional_prices
  has_many :reverse_conditional_prices, class_name: 'ConditionalPrice',
           foreign_key: 'conditional_option_id'
  # In app/models/option.rb
  has_many :source_constraints, class_name: 'OptionConstraint', foreign_key: 'source_option_id', dependent: :destroy
  has_many :target_constraints, class_name: 'OptionConstraint', foreign_key: 'target_option_id', dependent: :destroy

  validates :price, numericality: { greater_than_or_equal_to: 0 }
end