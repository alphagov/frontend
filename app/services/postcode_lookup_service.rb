require "ostruct"

class PostcodeLookupService
  ORDNANCE_SURVEY_CUSTODIAN_CODE = 7655

  attr_reader :postcode

  def initialize(postcode)
    @postcode = Postcode.new(postcode)
    response = Frontend.locations_api.results_for_postcode(@postcode.to_s)

    @results = response["results"] || []
    @results.delete_if { it["local_custodian_code"] == ORDNANCE_SURVEY_CUSTODIAN_CODE }

    raise Postcode::NoResultsPostcodeError if @results.empty?
  rescue GdsApi::HTTPNotFound => e
    if e.http_body
      error_body = JSON.parse(e.http_body)
      raise Postcode::CrownDependencyPostcodeError if error_body["postcode_category"] == "CROWN_DEPENDENCY"
    end

    raise Postcode::NotFoundPostcodeError
  rescue GdsApi::HTTPClientError, Postcode::InvalidPostcodeError
    raise LocationError, "invalidPostcodeFormat"
  end

  def local_custodian_codes
    @results.map { |r| r["local_custodian_code"] }.uniq
  end

  def addresses
    @addresses ||= @results.map do |result|
      OpenStruct.new(
        address: result["address"],
        local_custodian_code: result["local_custodian_code"],
      )
    end
  end
end
