class Product < ApplicationRecord
  has_many :parts
  has_many :cart_items
end