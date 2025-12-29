# frozen_string_literal: true

# A role is a collection of permissions that can be assigned to another model (asignee).
# An asignee can have multiple roles. Roles are sorted by a `sort` column, which determines
# the order in which permissions are evaluated. Roles with a lower `sort` value take precedence.
#
# To add a new permission option, simply add a new key to the `PERMISSIONS` hash with a unique integer.
class Role < ApplicationRecord
  has_many :role_assignments, dependent: :destroy
  has_many :assignees, through: :role_assignments

  # Each permission is a bit in the permissions bitmask, designated by an integer
  # representing the position of the bit. These integers should never change.
  # A new permission can be created by adding a new key to the hash with a unique integer.
  PERMISSIONS = {
      receive_emails: 0,
      access_portal: 1,
      create_posts: 2,
      comment_on_posts: 3,
      create_events: 4,
      access_admin_portal: 5
    }

  # Override the permissions setter to parse a hash into a bitmask.
  def permissions=(value)
    return super unless value.is_a?(Hash)

    super(parse_permissions_hash(value))
  end

  # Changes a single permission in the bitmask. Does not save the model.
  def set_permission(permission, enabled)
   result = if enabled
      permissions.to_i(2) | (1 << PERMISSIONS[permission])
   else
      permissions.to_i(2) & (0 << PERMISSIONS[permission])
   end

    self.permissions = result.to_s(2)
  end

  # Changes a single permission in the bitmask and saves the model.
  # Returns true if the model saved successfully.
  def set_permission!(permission, enabled)
    set_permission(permission, enabled)
    save
  end

  # Override the negated permissions setter to parse a hash into a bitmask.
  def negated_permissions=(value)
    return super unless value.is_a?(Hash)

    super(parse_permissions_hash(value))
  end

  # Changes a single negated permission in the bitmask. Does not save the model.
  def set_negated_permission(permission, enabled)
    result = if enabled
      negated_permissions.to_i(2) | (1 << PERMISSIONS[permission])
    else
      negated_permissions.to_i(2) & (0 << PERMISSIONS[permission])
    end

    self.negated_permissions = result.to_s(2)
  end

  # Changes a single negated permission in the bitmask and saves the model.
  # Returns true if the model saved successfully.
  def set_negated_permission!(permission, enabled)
    set_negated_permission(permission, enabled)
    save
  end

  private

  # Parses a hash into a bitmask.
  def parse_permissions_hash(hash)
    # Initialize the bitmask to 0 so all permissions are disabled by default.
    mask = 0

    # Iterate over the hash and set the bits in the bitmask.
    hash.each do |permission, enabled|
      # If the permission is not in the PERMISSIONS hash, skip it.
      next unless PERMISSIONS.key?(permission.to_sym)

      # If the permission is enabled, flip the corresponding bit.
      mask |= (1 << PERMISSIONS[permission.to_sym]) if ActiveModel::Type::Boolean.new.cast(enabled)
    end

    # Return the bitmask as a string of binary digits.
    mask.to_s(2)
  end
end
