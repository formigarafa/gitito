require "test_helper"

# workaround start
# Capybara 3.40 workaround to invalid browser clearing storage with origin "*"
# To be removed once Capybara fix it.
require "capybara/selenium/driver"
module ChromeStorageClearing
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
    origin = session&.server&.base_url
    super(cmd, params.merge(origin: origin)) if origin
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend ChromeStorageClearing
# workaround end

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]

  # Signs in through the login box; fixture users all have "password".
  def sign_in_as(user, password: "password")
    visit new_session_path
    fill_in "email", with: user.email
    fill_in "password", with: password
    click_on "Sign in"
    assert_text "Signed in successfully."
  end

  # Does what opens the confirmation dialog, in the block, checks what the
  # dialog asks and answers it with its button named +with+.
  def confirm_dialog(message, with: "Confirm")
    yield

    within "dialog[open]" do
      assert_text message
      click_on with
    end
  end
end
