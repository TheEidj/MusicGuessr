# app/controllers/api/users_controller.rb
class Api::UsersController < ApplicationController
  def index
    users = [
      { id: 1, name: "Alice", email: "alice@example.com" },
      { id: 2, name: "Bob", email: "bob@example.com" }
    ]
    render json: users
  end
end
