# == Schema Information
#
# Table name: products
#
#  id         :bigint           not null, primary key
#  title      :string
#  code       :string
#  stock      :integer          default(0)
#  price      :integer          default(0)
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class Product < ApplicationRecord

  has_many :shopping_cart_products # un producto puede estar en varios shopping cart products
  #ejemplo: p.shopping_cart_products.first.shopping_cart.user --> para obtener el o los productos de algún shopping cart products y el usuario que los tiene
  #save
  before_save :validate_product
  after_save :send_notification
  after_save :push_notification, if: :discount?

  #Esta notificación nos informa si un producto cambio el precio.. y nos da el precio que tenia
  before_update :price_notification_changed, if: :price_changed?
  #Esta notificación se ejecuta si el stock del producto llega a su limite
  after_update :send_notification_stock, if: :stock_limit?

  validates :title, :code, presence: { message: "Es necesario definir el %{attribute}" }

  #validación con una clase
  validates_with ProductValidator

  # scope con argumentos. Lo llamamos Product.available o Product.available(20)
  scope :available, -> (min=1) { where('stock >= ?', min) }
  scope :order_price_desc, -> { order ('price DESC') }
  # podemos unir scope, por ejemplo Product.available(11).order_price_desc.count


  def discount?
    self.total < 10  
  end

  def total
    self.price / 100
  end

  private

    def stock_limit?
      self.saved_change_to_stock? && self.stock <= 5
      #el método saved_change_to_attribute? nos dice si cambio luego de ser persistido
      #mientras que attribute_changed? nos dice si cambio antes de ser persistido
    end

    def validate_product
      puts "\n\n\n Un nuevo producto será añadido"
    end

    def send_notification
      puts "\n\n\n Un nuevo producto FUE añadido: #{self.title} - $#{self.total}"
    end

    def push_notification
      puts "\n\n\n Un nuevo producto se encuentra en descuento: #{self.title} - $#{self.total}"
    end

    def price_notification_changed
      puts "\n\n\n El precio del producto #{self.title} , ha sido modificado de #{self.price_was} a #{self.price}"
    end

    def send_notification_stock
      puts "\n\n\n El Stock del producto: #{self.title} , llego a su limite: #{self.stock}"
    end
end
