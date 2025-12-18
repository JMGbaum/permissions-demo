# frozen_string_literal: true

module RoleAssignable
  extend ActiveSupport::Concern

  included do
    has_many :role_assignments, as: :assignee, dependent: :destroy
    has_many :roles, through: :role_assignments

    # starting with the lowest role, add the positive permissions and remove the
    # negated permissions to create the final permissions bitmask
    def permissions
      @permissions ||= roles.order(sort: :desc).reduce(0) do |result, role|
        (result | role.permissions.to_i(2)) & ~role.negated_permissions.to_i(2)
      end
    end

    Role::PERMISSIONS.each do |permission, value|
      define_method("#{permission}?") do
        (permissions & (1 << value)) != 0
      end
    end
  end
end
