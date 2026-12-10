module NationalApplicability
  extend ActiveSupport::Concern

  included do
    def national_applicability
      content_store_response.dig("details", "national_applicability")&.deep_symbolize_keys
    end

    def valid_nations_count
      (national_applicability || {}).values.count { it[:applicable] }
    end
  end
end
