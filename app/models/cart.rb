class Cart < ApplicationRecord
  has_many :cart_items, dependent: :destroy
  has_many :products, through: :cart_items

  validates :session_token, presence: true, uniqueness: true
  validates :email, uniqueness: true, allow_nil: true

  # Find or create cart by session token
  def self.find_or_create_by_session_token(token)
    find_by(session_token: token) || create(session_token: token)
  end

  # Calculate total price for all items in cart
  def total_price
    cart_items.sum(&:total_price)
  end
end