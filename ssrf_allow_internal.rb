# frozen_string_literal: true

# ============================================================================
# 本地开发专用：放宽 Chatwoot 出站 webhook 的 SSRF 防护，允许投递到内网服务
# （ai-hub connector 运行在 docker 网络内部，如 http://connector:4000）。
#
# 背景：Chatwoot 的 SsrfFilter 默认拒绝所有非公网 IP 的主机名，导致本地自托管时
#       无法把 webhook 推到同网络的 connector。生产环境中 connector 由公网域名
#       （connector.<域名>）提供服务，SsrfFilter 不会拦截，此文件应移除。
#
# 仅放行 RFC1918 私网 + 回环，不影响对外请求的安全校验。
# ============================================================================

require 'ssrf_filter'

Rails.application.config.after_initialize do
  next unless Rails.env.production? # 仅本自托管本地环境需要（RAILS_ENV=production）

  class SsrfFilter
    class << self
      # 覆盖默认的私网 IP 判定：对私网/回环返回 false（视为安全），其余交回原逻辑
      def unsafe_ip_address?(ipaddr)
        return false if ipaddr.private? || ipaddr.loopback?

        super
      end
    end
  end
end
