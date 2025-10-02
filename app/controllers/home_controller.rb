class HomeController < ApplicationController
  def index
    # Buscador
    if params[:query].present?
      @featured_products = Product.where("title ILIKE ? OR code ILIKE ?", "%#{params[:query]}%", "%#{params[:query]}%")
    else
      # Productos destacados por stock >0 y recientes
      @featured_products = Product.available.order(created_at: :desc).limit(6)
    end

    # Productos recientes para el carrusel
    @recent_products = Product.available.order(created_at: :desc).limit(10)

    @current_cart = current_user&.shopping_cart || ShoppingCart.new
  end
end