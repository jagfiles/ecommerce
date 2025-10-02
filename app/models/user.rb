# == Schema Information
#
# Table name: users
#
#  id         :bigint           not null, primary key
#  username   :string           not null
#  email      :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
  :recoverable, :rememberable, :validatable

  has_many :shopping_carts
  has_one :shopping_cart, -> { where(active:true).order('id DESC')} #el carrito activo que tiene el usuario

  # (*) Para saber los productos que lleva un usuario, podemos hacer: user.shopping_cart.shopping_cart_products.first.product.title
  #
  #(*) Listar productos, resolviendo problema n+1 querys:
  #                  user.shopping_cart.shopping_cart_products.includes(:product).each do |scp|
  #                         product = scp.product
  #                         puts product.title
  #                  end
  #      Consulta sin resolver:            
  #                    user.shopping_cart.shopping_cart_products.each do |scp|
  #                         product = scp.product
  #                         puts product.title
  #                    end
  #
  #
  #Si existe un carrito activo → lo devuelve. Si no existe → lo crea automáticamente.
  def current_cart
    shopping_cart || shopping_carts.create!(active: true, status: :created, total: 0)
  end
end
