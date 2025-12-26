module ZenAdmin
  class Asset < ApplicationRecord
    self.table_name = "zen_admin_assets"
    has_one_attached :file

    zen_admin do |resource|
      resource.label :'zen_admin.models.asset.fields.file', :'zen_admin.models.asset.fields.file'
      resource.menu label: :'zen_admin.builtin.assets', icon: "fas fa-images", position: 99, group: "系统管理"
      resource.soft_delete = false
      resource.enable_batch_actions
      resource.batch_action :delete, label: :'zen_admin.actions.delete', type: :danger, confirm: I18n.t('zen_admin.ui.confirm_delete') do |records|
        records.destroy_all
      end
      
      resource.list do
        field :file, label: :'zen_admin.models.asset.fields.file'
        field :name, label: :'zen_admin.models.asset.fields.name'
        field :id, label: :'zen_admin.models.asset.fields.id' do |asset|
          if asset.file.attached?
            url = Rails.application.routes.url_helpers.rails_blob_url(asset.file, host: "localhost:3000") rescue "#"
            render "zen_admin/builtin/copy_button", url: url
          end
        end
        field :created_at, label: :'zen_admin.models.asset.fields.created_at'
      end

      resource.form do
        field :name, label: :'zen_admin.models.asset.fields.name', required: true
        field :file, label: :'zen_admin.models.asset.fields.file', type: :file
      end

      resource.show do
        field :name, label: :'zen_admin.models.asset.fields.name'
        field :file, label: :'zen_admin.models.asset.fields.file' do |asset|
          if asset.file.attached?
            url = Rails.application.routes.url_helpers.rails_blob_url(asset.file, host: "localhost:3000") rescue ""
            render "zen_admin/builtin/file_link", url: url
          end
        end
      end
    end
  end
end
