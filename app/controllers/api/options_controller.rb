class Api::OptionsController < ApplicationController
  def available
    cart = Cart.find(params[:cart_id])
    service = OptionAvailabilityService.new(cart)
    options_data = service.calculate

    render json: { options: options_data }
  end
end
