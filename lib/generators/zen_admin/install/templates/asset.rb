module ZenAdmin
  class Asset < ApplicationRecord
    self.table_name = "zen_admin_assets"
    has_one_attached :file

    zen_admin do |resource|
      resource.label :'zen_admin.builtin.assets', :'zen_admin.builtin.assets'
      resource.menu label: :'zen_admin.builtin.assets', icon: "fas fa-images", position: 99
      resource.enable_batch_actions
      resource.batch_action :delete, label: I18n.t('zen_admin.actions.bulk_delete'), type: :danger, confirm: I18n.t('zen_admin.ui.confirm_delete') do |records|
        records.destroy_all
      end
      
      resource.search do
        field :name
      end

      resource.list do
        field :file, label: "Preview"
        field :name, label: "Name"
        field :id, label: I18n.t('zen_admin.actions.copy') do |asset|
          if asset.file.attached?
            url = Rails.application.routes.url_helpers.rails_blob_url(asset.file, host: "localhost:3000") rescue "#"
            render "zen_admin/builtin/copy_button", url: url
          end
        end
        field :created_at, label: "Created At"
      end

      resource.form do
        field :name, label: "Name/Note", required: true
        field :file, label: "File", type: :file
      end

      resource.show do
        field :name, label: "Name"
        field :file, label: "Attachment Details" do |asset|
          if asset.file.attached?
            url = Rails.application.routes.url_helpers.rails_blob_url(asset.file, host: "localhost:3000") rescue ""
            render "zen_admin/builtin/file_link", url: url
          end
        end
      end
    end
  end
end
