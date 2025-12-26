ZenAdmin.configure do |config|
  # 是否开启管理后台 UI
  config.enable_ui = true

  # 后台访问路径
  config.admin_path = "/admin"

  # 设置显示时区
  config.time_zone = "Beijing"

  # 设置默认语言 (zh-CN, en)
  config.default_locale = :"zh-CN"

  # 默认初始账号（建议在通过指令创建真实用户后修改或删除）
  config.username = "admin"
  config.password = "password"
end