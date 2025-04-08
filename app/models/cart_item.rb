# app/models/cart_item.rb
class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product
  has_many :cart_item_selections, dependent: :destroy
  has_many :options, through: :cart_item_selections

  def total_price
    selected_option_ids = options.pluck(:id)

    return nil unless constraints_satisfied?(selected_option_ids)

    base_total = options.sum(:base_price)

    conditional_prices = ConditionalPrice
                           .where(option_id: selected_option_ids)
                           .where(conditional_option_id: selected_option_ids)

    conditional_prices.each do |conditional_price|
      option = options.find { |o| o.id == conditional_price.option_id }
      base_total -= option.base_price
      base_total += conditional_price.override_price
    end

    base_total
  end

  private

  def constraints_satisfied?(selected_option_ids)
    constraints = OptionConstraint
                    .where(source_option_id: selected_option_ids)

    constraints.all? do |constraint|
      constraint.satisfied?(selected_option_ids)
    end
  end
end