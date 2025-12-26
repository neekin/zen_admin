module ZenAdmin
  module Schema
    class Serializer
      def self.serialize(resource)
        {
          model: resource.model.name,
          list: resource.list_fields.map(&:to_h),
          form: resource.form_fields.map(&:to_h),
          filters: resource.filters.map(&:to_h),
          actions: resource.actions.map(&:to_h)
        }
      end
    end
  end
end
