# app/models/cart_item.rb
class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product
  has_many :cart_item_selections, dependent: :destroy
  has_many :options, through: :cart_item_selections

  # Calculate total price based on selected options
  def total_price
    cart_item_selections.sum(&:price_at_selection)
  end
end