# frozen_string_literal: true

# TODO: This monkeypatch should be removed once capybara fix their chrome v158 compatibility
# See: https://github.com/teamcapybara/capybara/issues/2865 for the issue.
# TODO: They need to cut a new version of capybara to include this fix. Once that is done, we can remove this
# monkeypatch and update the gemspec to require the new version of capybara.

module Cucumber
  module Rails
    module Capybara
      module CdpMonkeyPatch
        private

        def execute_cdp(cmd, params = {})
          return super unless cmd == 'Storage.clearDataForOrigin' && params[:origin] == '*'

          super('Network.clearBrowserCookies')
          return unless params[:storageTypes].include?('local_storage')

          origin = resolve_storage_origin
          return unless origin

          super(cmd, { origin: origin, storageTypes: 'local_storage' })
        end

        def resolve_storage_origin
          if ::Capybara.app_host
            uri = ::URI.parse(::Capybara.app_host)
            "#{uri.scheme}://#{uri.host}:#{uri.port}"
          elsif (server = ::Capybara.current_session.server)
            "http://#{server.host}:#{server.port}"
          end
        end
      end
    end
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(Cucumber::Rails::Capybara::CdpMonkeyPatch)
