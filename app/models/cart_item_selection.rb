class CartItemSelection < ApplicationRecord
  belongs_to :cart_item
  belongs_to :option

  validates :option_id, uniqueness: { scope: :cart_item_id }
  validate :unique_option_per_part

  private

  def unique_option_per_part
    part_id = option.part_id
    existing_selection = cart_item.cart_item_selections
                                  .joins(option: :part)
                                  .where(options: { part_id: part_id })
                                  .where.not(id: id)
                                  .exists?

    if existing_selection
      errors.add(:option, "already has another option selected for the same part")
    end
  end
end