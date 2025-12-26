module ZenAdmin
  class User < ApplicationRecord
    self.table_name = "zen_admin_users"
    has_secure_password

    has_and_belongs_to_many :roles, join_table: "zen_admin_users_roles"
    
    validates :username, presence: true, uniqueness: true

    zen_admin do |resource|
      resource.label :'zen_admin.models.user.one', :'zen_admin.models.user.other'
      resource.menu label: :'zen_admin.models.user.other', icon: "fas fa-users-cog", position: 90, visible: ZenAdmin.configuration.rbac_enable, group: "系统管理"
      resource.list do
        field :username, label: :'zen_admin.models.user.fields.username'
        field :roles, label: :'zen_admin.models.user.fields.roles'
        field :created_at, label: :'zen_admin.models.user.fields.created_at'
      end
      resource.form do
        field :username, label: :'zen_admin.models.user.fields.username', required: true
        field :password, label: :'zen_admin.models.user.fields.password', type: :password
        field :role_ids, label: :'zen_admin.models.user.fields.roles', type: :multi_select, collection: -> { ZenAdmin::Role.all.map { |r| [r.name, r.id] } }
      end
    end

    def can?(permission_name)
      super_admin? || permissions.include?(permission_name.to_s)
    end

    def super_admin?
      roles.any? { |r| r.code == "superadmin" }
    end

    def permissions
      @permissions ||= roles.includes(:permissions).flat_map { |r| r.permissions.map(&:code) }.uniq
    end
  end
end
