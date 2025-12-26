module ZenAdmin
  class ResourcePolicy < ApplicationPolicy
    def index?
      check_permission("index")
    end

    def show?
      check_permission("show")
    end

    def create?
      check_permission("create")
    end

    def update?
      check_permission("update")
    end

    def destroy?
      check_permission("destroy")
    end

    private

    def check_permission(action)
      return true if user.respond_to?(:super_admin?) && user.super_admin?
      
      # Handle both class (index) and instance (member)
      klass = record.is_a?(Class) ? record : record.class
      resource_name = klass.name.underscore.pluralize.gsub('/', '_')
      
      user.can?("#{resource_name}:#{action}")
    end
  end
end
