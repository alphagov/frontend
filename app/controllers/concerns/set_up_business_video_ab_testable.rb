module SetUpBusinessVideoAbTestable
  extend ActiveSupport::Concern

  TEST_PATH = "/set-up-business".freeze

  included do
    helper_method :set_up_business_video_ab_test_page?,
                  :set_up_business_video_variant,
                  :show_set_up_business_video?

    after_action :configure_set_up_business_video_response,
                 if: :set_up_business_video_ab_test_page?
  end

private

  def set_up_business_video_page?
    request.path == TEST_PATH && request.format.html?
  end

  def draft_preview?
    params[:token].present?
  end

  def set_up_business_video_ab_test_page?
    set_up_business_video_page? && !draft_preview?
  end

  def set_up_business_video_variant
    @set_up_business_video_variant ||= GovukAbTesting::AbTest.new(
      "HmrcVideo",
      allowed_variants: %w[A B Z],
      control_variant: "Z",
    ).requested_variant(request.headers)
  end

  def show_set_up_business_video?
    set_up_business_video_page? && (draft_preview? || set_up_business_video_variant.variant?("B"))
  end

  def configure_set_up_business_video_response
    set_up_business_video_variant.configure_response(response)
  end
end
