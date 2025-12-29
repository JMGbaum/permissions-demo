# frozen_string_literal: true

# This concern adds role assignment and permission checking to a model.
# Simply include this concern in your model and you will have access to the
# permissions engine.
#
# Example:
# class User < ApplicationRecord
#   include RoleAssignable
# end
#
# user = User.first
# user.roles
# user.permissions # => 0b010001
# user.receive_emails? # => true
# user.access_portal? # => false
# user.create_events? # => true
module RoleAssignable
  extend ActiveSupport::Concern

  included do
    has_many :role_assignments, as: :assignee, dependent: :destroy
    has_many :roles, -> { order(:sort) }, through: :role_assignments

    # Starting with the lowest role (highest sort value), add the positive
    # permissions and remove the negated permissions to create the final
    # permissions bitmask for this asignee.
    def permissions
      @permissions ||= roles.order(sort: :desc).reduce(0) do |result, role|
        # Flip positive permissions to 1, then negated permissions to 0.
        (result | role.permissions.to_i(2)) & ~role.negated_permissions.to_i(2)
      end
    end

    # Define a boolean method for each permission.
    Role::PERMISSIONS.each do |permission, value|
      define_method("#{permission}?") do
        (permissions & (1 << value)) != 0
      end
    end
  end
end
