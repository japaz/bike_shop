require 'test_helper'

class Api::OptionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @cart = carts(:one)
    @cart_item = cart_items(:one)
  end

  test "should get available options" do
    @cart_item.options << fixture(:options, :road_wheels, :rim_color_blue)
    @cart_item.save!

    get available_api_options_url(cart_id: @cart.id)
    assert_response :success
    
    json_response = JSON.parse(response.body)
    assert_includes json_response, "options"
    assert json_response["options"].is_a?(Array)
    assert_not_empty json_response["options"]
  end
  
  test "should mark selected options correctly" do
    @cart_item.options << fixture(:options, :road_wheels, :rim_color_blue)
    @cart_item.save!

    get available_api_options_url(cart_id: @cart.id)
    json_response = JSON.parse(response.body)
    
    road_wheels = json_response["options"].find { |o| o["id"] == fixture(:options, :road_wheels).id }
    rim_color_blue = json_response["options"].find { |o| o["id"] == fixture(:options, :rim_color_blue).id }
    fat_bike_wheels = json_response["options"].find { |o| o["id"] == fixture(:options, :fat_bike_wheels).id }
    
    assert road_wheels["selected"]
    assert rim_color_blue["selected"]
    refute fat_bike_wheels["selected"]
  end
  
  test "should apply conditional pricing correctly" do
    @cart_item.options << fixture(:options, :full_suspension)
    @cart_item.save!
    
    get available_api_options_url(cart_id: @cart.id)
    json_response = JSON.parse(response.body)
    
    matte_frame = json_response["options"].find { |o| o["id"] == fixture(:options, :matte_frame).id }
    
    assert_equal 50.00, matte_frame["adjusted_price"].to_f
  end
  
  test "should respect 'excludes' constraints" do
    @cart_item.options << fixture(:options, :fat_bike_wheels)
    @cart_item.save!
    
    get available_api_options_url(cart_id: @cart.id)
    json_response = JSON.parse(response.body)
    
    rim_color_red = json_response["options"].find { |o| o["id"] == fixture(:options, :rim_color_red).id }
    
    assert rim_color_red["excluded"]
  end
  
  test "should respect 'requires' constraints" do
    # Add mountain_wheels which requires full_suspension
    @cart_item.options << fixture(:options, :mountain_wheels)
    @cart_item.save!
    
    get available_api_options_url(cart_id: @cart.id)
    json_response = JSON.parse(response.body)
    
    full_suspension = json_response["options"].find { |o| o["id"] == fixture(:options, :full_suspension).id }
    
    assert full_suspension["required"]
  end
  
  test "should detect selected parts correctly" do
    get available_api_options_url(cart_id: @cart.id)
    json_response = JSON.parse(response.body)
    
    # Options from selected parts should be marked
    wheel_options = json_response["options"].select { |o| o["id"].in?([fixture(:options, :road_wheels).id, fixture(:options, :mountain_wheels).id, fixture(:options, :fat_bike_wheels).id]) }
    rim_color_options = json_response["options"].select { |o| o["id"].in?([fixture(:options, :rim_color_blue).id, fixture(:options, :rim_color_red).id]) }
    
    # All wheel options should have part_selected=true since we selected road_wheels
    wheel_options.each do |option|
      assert option["part_selected"], "Wheel option #{option['name']} should have part_selected=true"
    end
    
    # All rim_color options should have part_selected=true since we selected rim_color_blue
    rim_color_options.each do |option|
      assert option["part_selected"], "Rim color option #{option['name']} should have part_selected=true"
    end
  end
end

