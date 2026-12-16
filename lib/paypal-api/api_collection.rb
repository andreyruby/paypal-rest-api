# frozen_string_literal: true

require "uri"

module PaypalAPI
  #
  # Base class for all PayPal API collections classes
  #
  class APICollection
    # @return current client
    attr_reader :client

    # Initializes API collection
    #
    # @param client [Client] current client
    #
    # @return [Collection] APIs collection
    #
    def initialize(client)
      @client = client
    end

    # @return global client
    def self.client
      PaypalAPI.client
    end

    # Encodes ID as one URI path segment
    # @param id [String, Integer] ID
    # @return [String] Encoded URI component
    # @raise [ArgumentError] if ID is empty, "." or ".."
    def encode(id)
      self.class.encode(id)
    end

    # Encodes ID as one URI path segment.
    #
    # Empty, "." and ".." IDs are rejected: URI.join resolves "." and ".." path
    # segments, so such an ID would change the requested endpoint, e.g.
    # "/v2/checkout/orders/../capture" becomes "/v2/checkout/capture".
    #
    # @param id [String, Integer] ID
    # @return [String] Encoded URI component
    # @raise [ArgumentError] if ID is empty, "." or ".."
    def self.encode(id)
      id = id.to_s
      raise ArgumentError, "Invalid ID #{id.inspect}" if id.empty? || id == "." || id == ".."

      URI.encode_uri_component(id)
    end
  end
end
