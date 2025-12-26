module ZenAdmin
  module Api
    class SchemaController < ApplicationController
      def show
        resource_name = params[:resource]
        model = resource_name.classify.constantize
        resource = ZenAdmin::Registry.instance[model]
        raise ActiveRecord::RecordNotFound unless resource

        schema = ZenAdmin::Schema::Serializer.serialize(resource)
        render json: schema
      end
    end
  end
end
