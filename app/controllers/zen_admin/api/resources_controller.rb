module ZenAdmin
  module Api
    class ResourcesController < ApplicationController
      before_action :find_resource

      def index
        records = @resource.model.all
        fields = @resource.list_fields.map(&:name)
        render json: records.as_json(only: fields)
      end

      def show
        record = @resource.model.find(params[:id])
        fields = @resource.form_fields.map(&:name)
        render json: record.as_json(only: fields)
      end

      def create
        record = @resource.model.new
        permitted_params = params.require(@resource.name.singularize).permit(@resource.form_fields.map(&:name))
        record.assign_attributes(permitted_params)
        if record.save
          render json: record.as_json(only: @resource.form_fields.map(&:name)), status: :created
        else
          render json: record.errors, status: :unprocessable_entity
        end
      end

      def update
        record = @resource.model.find(params[:id])
        permitted_params = params.require(@resource.name.singularize).permit(@resource.form_fields.map(&:name))
        if record.update(permitted_params)
          render json: record.as_json(only: @resource.form_fields.map(&:name))
        else
          render json: record.errors, status: :unprocessable_entity
        end
      end

      def destroy
        record = @resource.model.find(params[:id])
        record.destroy
        head :no_content
      end

      private

      def find_resource
        resource_name = params[:resource_name]
        model = resource_name.classify.constantize
        @resource = ZenAdmin::Registry.instance[model]
        raise ActiveRecord::RecordNotFound unless @resource
      end
    end
  end
end
