class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :unstoppable_domain, null: false
      t.string :wallet_address, null: false
      t.string :email
      t.string :name
      t.string :nickname
      t.string :avatar_url
      t.boolean :email_verified, default: false
      t.string :wallet_type_hint
      t.text :eip4361_message
      t.text :eip4361_signature
      t.text :access_token
      t.text :refresh_token
      t.datetime :token_expires_at

      t.timestamps
    end

    add_index :users, :unstoppable_domain, unique: true
    add_index :users, :wallet_address
  end
end
