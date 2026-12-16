# frozen_string_literal: true

require "uri"
require "zlib"

module PaypalAPI
  #
  # Webhook Verifier
  #
  # Implements PayPal webhooks message verification
  # @see https://developer.paypal.com/api/rest/webhooks/rest/#message-verification
  #
  # @api private
  #
  class WebhookVerifier
    # Error that can happen when verifying webhook when some required headers are missing
    class MissingHeader < StandardError
    end

    # Path of PayPal webhook certificates, for example
    # +https://api.paypal.com/v1/notifications/certs/CERT-360caa42-fca2a594-ab66f33d+
    CERT_PATH_REGEXP = %r{\A/v1/notifications/certs/[A-Za-z0-9_-]+\z}

    # @return [Client] current client
    attr_reader :client

    def initialize(client)
      @client = client
    end

    # Verifies Webhook with the PayPal self verification method.
    #
    # It requires one-time request to download and cache certificate.
    #
    # Returns false, without asking PayPal to verify the webhook online, when:
    # - the +paypal-cert-url+ header is not a URL of a PayPal webhook certificate
    #   (no HTTP request is made: the header comes from the incoming request, so
    #   anyone can set it; downloading a certificate from an arbitrary URL would
    #   let an attacker sign forged webhooks with their own key, and make this
    #   server send requests to any address);
    # - the +paypal-auth-algo+ header is not a SHA256 algorithm (PayPal signs
    #   webhooks with SHA256withRSA);
    # - PayPal does not have the certificate (4xx response, except 429);
    # - the signature is invalid.
    #
    # Online verification is not used as a fallback: an attacker could make this
    # server call PayPal with its access token for every forged webhook. Use
    # +PaypalAPI::Webhooks.verify+ to verify a webhook online (postback method).
    #
    # @see https://developer.paypal.com/api/rest/webhooks/rest/#self-verification-method
    #
    # @param webhook_id [String] Webhook ID provided by PayPal when registering webhook for your URL
    # @param headers [Hash] webhook request headers
    # @param raw_body [String] webhook request raw body string
    #
    # @raise [MissingHeader] if a required header is missing
    # @raise [Error] if certificate download fails with a network error, 429 or 5xx response
    #
    # @return [Boolean]
    def call(webhook_id:, headers:, raw_body:)
      auth_algo = paypal_auth_algo(headers)
      transmission_sig = paypal_transmission_sig(headers)
      transmission_id = paypal_transmission_id(headers)
      transmission_time = paypal_transmission_time(headers)
      cert_url = paypal_cert_url(headers)

      return false unless paypal_cert_url?(cert_url)
      return false unless auth_algo.downcase.start_with?("sha256")

      openssl_pub_key = certificate_public_key(cert_url)
      return false unless openssl_pub_key

      signature = paypal_signature(transmission_sig)
      checked_data = "#{transmission_id}|#{transmission_time}|#{webhook_id}|#{Zlib.crc32(raw_body)}"
      openssl_pub_key.verify(OpenSSL::Digest.new("SHA256"), signature, checked_data)
    rescue OpenSSL::PKey::PKeyError
      false
    end

    private

    # Checks certificate URL is an HTTPS URL of a PayPal webhook certificate
    # on a PayPal REST API host of the current environment (exact host match).
    def paypal_cert_url?(cert_url)
      uri = URI.parse(cert_url)

      client.env.api_uri?(uri) &&
        uri.userinfo.nil? &&
        uri.query.nil? &&
        uri.fragment.nil? &&
        CERT_PATH_REGEXP.match?(uri.path)
    rescue URI::Error
      false
    end

    def paypal_signature(transmission_sig)
      transmission_sig.unpack1("m") # decode base64
    end

    def paypal_transmission_sig(headers)
      headers["paypal-transmission-sig"] || (raise MissingHeader, "No `paypal-transmission-sig` header")
    end

    def paypal_transmission_id(headers)
      headers["paypal-transmission-id"] || (raise MissingHeader, "No `paypal-transmission-id` header")
    end

    def paypal_transmission_time(headers)
      headers["paypal-transmission-time"] || (raise MissingHeader, "No `paypal-transmission-time` header")
    end

    def paypal_cert_url(headers)
      headers["paypal-cert-url"] || (raise MissingHeader, "No `paypal-cert-url` header")
    end

    def paypal_auth_algo(headers)
      headers["paypal-auth-algo"] || (raise MissingHeader, "No `paypal-auth-algo` header")
    end

    # Returns certificate public key, or nil when PayPal has no such certificate
    def certificate_public_key(cert_url)
      client.config.certs_cache.fetch("PaypalRestAPI.certificate.#{cert_url}") do
        client.get(cert_url, headers: {"authorization" => nil}).http_body
      end
    rescue OpenSSL::X509::CertificateError
      nil
    rescue Errors::FailedRequest => error
      raise unless unknown_certificate_error?(error)

      nil
    end

    # 4xx errors, except 429 Too Many Requests, mean the certificate does not exist
    def unknown_certificate_error?(error)
      !error.is_a?(Errors::TooManyRequests) && (400..499).cover?(error.response.http_status)
    end
  end
end
