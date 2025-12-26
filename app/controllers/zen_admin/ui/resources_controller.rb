module ZenAdmin
  module Ui
    class ResourcesController < ApplicationController
      layout -> { turbo_frame_request? ? false : "zen_admin/application" }
      before_action :find_resource

      def index
        scope = @resource.model.all
        if @resource.includes_list.any?
          scope = scope.includes(*@resource.includes_list)
        end
        @records = scope
      end

      def show
        @record = @resource.model.find(params[:id])
        render layout: false if turbo_frame_request?
      end

      def new
        @record = @resource.model.new
      end

      def create
        @record = @resource.model.new(permitted_params)
        respond_to do |format|
          if @record.save
            format.html { redirect_to ui_resources_path(@resource.name), notice: "#{@resource.model.name} was successfully created." }
            format.turbo_stream { flash.now[:notice] = "#{@resource.model.name} was successfully created." }
          else
            format.html { render :new, status: :unprocessable_entity, layout: (false if turbo_frame_request?) }
          end
        end
      end

      def edit
        @record = @resource.model.find(params[:id])
        render layout: false if turbo_frame_request?
      end

      def update
        @record = @resource.model.find(params[:id])
        respond_to do |format|
          if @record.update(permitted_params)
            format.html { redirect_to ui_resources_path(@resource.name), notice: "#{@resource.model.name} was successfully updated." }
            format.turbo_stream { flash.now[:notice] = "#{@resource.model.name} was successfully updated." }
          else
            format.html { render :edit, status: :unprocessable_entity, layout: (false if turbo_frame_request?) }
          end
        end
      end

      def destroy
        @record = @resource.model.find(params[:id])
        @record.destroy
        
        respond_to do |format|
          format.html { redirect_to ui_resources_path(@resource.name), notice: "#{@resource.model.name} was successfully destroyed." }
          format.turbo_stream do
             flash.now[:notice] = "#{@resource.model.name} was successfully destroyed."
             # Implicitly renders destroy.turbo_stream.erb if it exists, otherwise I should render inline here?
             # I'll create the template.
          end
        end
      end

      private

      def find_resource
        resource_name = params[:resource_name]
        model = resource_name.classify.constantize
        @resource = ZenAdmin::Registry.instance[model]
        
        unless @resource
          available = ZenAdmin::Registry.instance.all.map(&:model_name).join(", ")
          raise ActiveRecord::RecordNotFound, "Resource '#{resource_name}' (Model: #{model}) not found in ZenAdmin Registry. Registered: [#{available}]"
        end
      end

      def permitted_params
        params.require(@resource.name.singularize).permit(@resource.form_fields.map(&:name))
      end
    end
  end
end
