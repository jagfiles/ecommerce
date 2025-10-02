class ShoppingCartsController < ApplicationController
  before_action :set_shopping_cart

  def show
  end

  def add_product
    product = Product.find(params[:product_id])
    cart_product = @shopping_cart.shopping_cart_products.find_or_initialize_by(product: product)
    cart_product.quantity += 1
    cart_product.save

    redirect_to shopping_cart_path(@shopping_cart), notice: "#{product.title} agregado al carrito"
  end

  private

  def set_shopping_cart
    @shopping_cart = current_user.shopping_carts.find_or_create_by(active: true)
  end
end
