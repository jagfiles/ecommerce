# == Schema Information
#
# Table name: shopping_carts
#
#  id         :bigint           not null, primary key
#  total      :integer
#  user_id    :bigint           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  active     :boolean          default(FALSE)
#  status     :integer          default(0)
#
class ShoppingCart < ApplicationRecord

  include AASM

  belongs_to :user
  has_many :shopping_cart_products # un shoppingcart puede estar en varios shopping cart products
  has_many :products, through: :shopping_cart_products

  enum status: [:created, :canceled, :payed, :completed] #con esto podemos usar los métodos SC.created? SC.canceled!

  aasm column: 'status' do
    #definición de estados para la maquina de estados
    state :created, initial: true
    state :canceled
    state :payed
    state :completed

    #definición de transciciones permitidas
    event :cancel do
      transitions from: :created, to: :canceled
    end

    event :pay do
      transitions from: :created, to: :payed
    end

    event :complete do
      transitions from: :payed, to: :completed
    end

  end

  def price
    self.total / 100
  end

  def update_total!
    self.update(total: self.get_total4)
  end

  def payed! #sobrescribimos el método payed del enum status  => si se paga se descuenta la cantidad de productos del stock
    ActiveRecord::Base.transaction do #con las transacciones nos aseguramos que si no se ejecuta todo lo del bloque, se origina un rollback
      self.update!(status: :payed)

      self.products.each do |product|
        quantity = ShoppingCartProduct.find_by(shopping_cart_id: self.id, product_id: product.id).quantity

        product.with_lock do # con with_lock podemos bloquear el objeto y el métedo update en este caso.. por si no hay stock y otro carrito de compras tiene el mismo producto
          #sleep(30.seconds) - con sleep podemos ponerle un tiempo al bloqueo
          product.update!(stock: product.stock - quantity)
        end

      end
    end
  end

  def get_total #una manera de terer el total del carrito de compras teniendo en cuenta sus productos
    total = 0
    self.shopping_cart_products.includes(:product).each do |scp|
      puts "Producto: #{scp.product.title} - Precio: #{scp.product.price}"
      total += scp.product.price
    end
    total
  end

  def get_total2
    total = 0
    self.products.each do |p|
      puts "Producto: #{p.title} - Precio: #{p.price}"
      total += p.price
    end
    total
  end

  def get_total3
    ShoppingCart.joins(:shopping_cart_products)
    .joins(:products)
    .where(shopping_carts: { id: self.id })
    .group(:shopping_cart_products)
    .select('SUM(products.price) AS total')[0].total
  end

  def get_total4 #hace los totales teniendo en cuenta la cantidad de cada producto, es decir, por ejemplo 2 mouse.. 
    Product.joins(:shopping_cart_products)
    .where(shopping_cart_products: {shopping_cart_id: self.id})
    .select('SUM(products.price * shopping_cart_products.quantity) AS total2')[0].total2
  end

  def payed2! #sobrescribimos el método payed del enum status  => si se paga se descuenta la cantidad de productos del stock
    ActiveRecord::Base.transaction do
      self.update!(status: :payed)

      self.products.select('products.id, products.price, products.stock, products.title, products.code, shopping_cart_products.quantity').each do |product|
        product.update!(stock: product.stock - product.quantity)
      end
    end
  end

end
