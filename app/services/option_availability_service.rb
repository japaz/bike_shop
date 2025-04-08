class OptionAvailabilityService
  def initialize(cart)
    @cart = cart
    @selected_option_ids = cart.cart_items.includes(:options).flat_map { |item| item.options.pluck(:id) }
    @selected_parts_ids = cart.cart_items.flat_map { |item| item.product.parts.pluck(:id) }.uniq
    @all_options = Option.includes(:part).where(parts: { product_id: cart.product_ids })
    @option_constraints = OptionConstraint.joins(source_option: :part).where(parts: { product_id: cart.product_ids })
    @conditional_prices = ConditionalPrice.joins(option: :part).where(parts: { product_id: cart.product_ids })
  end

  def calculate
    @all_options.map do |option|
      {
        id: option.id,
        name: option.name,
        part_id: option.part_id,
        base_price: option.base_price,
        adjusted_price: calculate_conditional_price(option),
        in_stock: option.in_stock,
        excluded: excluded_by_constraints?(option),
        required: required_by_constraints?(option),
        part_selected: @selected_parts_ids.include?(option.part_id),
        selected: @selected_option_ids.include?(option.id)
      }
    end
  end

  private

  def calculate_conditional_price(option)
    conditional_price = @conditional_prices.find do |cp|
      cp.option_id == option.id && @selected_option_ids.include?(cp.conditional_option_id)
    end

    conditional_price ? conditional_price.override_price : option.base_price
  end

  def excluded_by_constraints?(option)
    @option_constraints.any? do |constraint|
      constraint.constraint_type == "excludes" &&
        constraint.target_option_id == option.id &&
        @selected_option_ids.include?(constraint.source_option_id)
    end
  end

  def required_by_constraints?(option)
    @option_constraints.any? do |constraint|
      constraint.constraint_type == "requires" &&
        constraint.target_option_id == option.id &&
        @selected_option_ids.include?(constraint.source_option_id)
    end
  end
end
