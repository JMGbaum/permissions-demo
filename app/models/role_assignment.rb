# frozen_string_literal: true

# A role assignment is a join model between a role and an asignee.
class RoleAssignment < ApplicationRecord
  belongs_to :role
  belongs_to :assignee, polymorphic: true
end
