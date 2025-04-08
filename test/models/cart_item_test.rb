require "test_helper"

class CartItemTest < ActiveSupport::TestCase
  test "total_price calculates correctly with no conditional prices" do
    cart_item = cart_items(:one) # Assuming a valid cart_item fixture
    cart_item.options << options(:full_suspension, :road_wheels) # Add options from fixtures

    expected_price = cart_item.options.sum(&:base_price)
    assert_equal expected_price, cart_item.total_price
  end

  test "total_price applies conditional prices correctly" do
    cart_item = cart_items(:one)
    cart_item.options << options(:matte_frame, :full_suspension) # Add options with conditional prices

    # Calculate expected price
    base_price = cart_item.options.sum(&:base_price)
    conditional_price = conditional_prices(:matte_frame_over_full_suspension).override_price
    expected_price = base_price - options(:matte_frame).base_price + conditional_price

    assert_equal expected_price, cart_item.total_price
  end

  test "total_price returns nil if constraints are not satisfied" do
    cart_item = cart_items(:one)
    cart_item.options << options(:fat_bike_wheels, :rim_color_red) # Add conflicting options

    assert_nil cart_item.total_price
  end
end