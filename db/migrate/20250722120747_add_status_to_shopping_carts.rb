class AddStatusToShoppingCarts < ActiveRecord::Migration[7.1]
  def change
    add_column :shopping_carts, :status, :integer, default: 0
  end
end

# creado 0 , cancelado 1, pagado 2, completado 3