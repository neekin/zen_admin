// 核心：引入 Rails 全局环境
import "@hotwired/turbo-rails"
import "controllers"
import "trix"
import "@rails/actiontext"

// 补全：必须引入并启动 ActiveStorage，它负责处理直传逻辑
import * as ActiveStorage from "@rails/activestorage"
ActiveStorage.start()

// 关键：虽然 Rails 7+ 倾向于不使用 UJS，但 Trix 的上传依然依赖它来自动处理 CSRF
// 或者我们需要手动配置。为了最稳妥，我们直接在全局环境启动
