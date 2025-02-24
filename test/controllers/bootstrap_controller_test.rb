require "test_helper"

class BootstrapControllerTest < ActionDispatch::IntegrationTest
  test "should get test" do
    get bootstrap_test_url
    assert_response :success
  end
end
