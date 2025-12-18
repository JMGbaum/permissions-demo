# frozen_string_literal: true

class Role < ApplicationRecord
  has_many :role_assignments, dependent: :destroy
  has_many :assignees, through: :role_assignments

  PERMISSIONS = {
      receive_emails: 0,
      access_portal: 1,
      create_posts: 2,
      comment_on_posts: 3,
      create_events: 4,
      access_admin_portal: 5
    }

  def permissions=(value)
    return super unless value.is_a?(Hash)

    super(parse_permissions_hash(value))
  end

  def set_permission(permission, enabled)
   result = if enabled
      permissions.to_i(2) | (1 << PERMISSIONS[permission])
   else
      permissions.to_i(2) & (0 << PERMISSIONS[permission])
   end

    self.permissions = result.to_s(2)
  end

  def set_permission!(permission, enabled)
    set_permission(permission, enabled)
    save
  end

  def negated_permissions=(value)
    return super unless value.is_a?(Hash)

    super(parse_permissions_hash(value))
  end

  def set_negated_permission(permission, enabled)
    result = if enabled
      negated_permissions.to_i(2) | (1 << PERMISSIONS[permission])
    else
      negated_permissions.to_i(2) & (0 << PERMISSIONS[permission])
    end

    self.negated_permissions = result.to_s(2)
  end

  def set_negated_permission!(permission, enabled)
    set_negated_permission(permission, enabled)
    save
  end

  private

  def parse_permissions_hash(hash)
    mask = 0
    hash.each do |permission, enabled|
      next unless PERMISSIONS.key?(permission.to_sym)

      mask |= (1 << PERMISSIONS[permission.to_sym]) if ActiveModel::Type::Boolean.new.cast(enabled)
    end

    mask.to_s(2)
  end
end
