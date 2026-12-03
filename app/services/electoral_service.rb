class ElectoralService
  MAX_RETRIES = 1

  attr_reader :body

  def initialize(postcode: nil, uprn: nil)
    @postcode = postcode
    @uprn = uprn
    @body = nil
  end

  def make_request
    retries = MAX_RETRIES
    @body = begin
      Rails.cache.fetch(request_url, expires_in: 1.minute) do
        JSON.parse(RestClient.get(request_url, {}))
      end
    rescue RestClient::InternalServerError => e
      raise e if retries <= 0

      retries -= 1
      retry
    end
  end

private

  attr_reader :postcode, :uprn

  def request_url
    endpoint = postcode.present? ? "postcode/#{postcode}" : "address/#{uprn}"
    "#{api_base_path}/#{endpoint}?token=#{api_key}"
  end

  def api_key
    ENV["ELECTIONS_API_KEY"]
  end

  def api_base_path
    ENV["ELECTIONS_API_URL"]
  end
end
