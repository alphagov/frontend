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
      Rails.cache.fetch(request_cache_key, expires_in: 1.minute) do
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

  def api_base_path
    ENV["ELECTIONS_API_URL"]
  end

  def api_key
    ENV["ELECTIONS_API_KEY"]
  end

  def endpoint
    postcode.present? ? "postcode/#{postcode}" : "address/#{uprn}"
  end

  def request_cache_key
    "ElectoralAPI/#{Digest::SHA256.hexdigest(endpoint)}"
  end

  def request_url
    "#{api_base_path}/#{endpoint}?token=#{api_key}"
  end
end
