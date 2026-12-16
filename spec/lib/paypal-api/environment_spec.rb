# frozen_string_literal: true

RSpec.describe PaypalAPI::Environment do
  let(:client_id) { "CLIENT_ID" }
  let(:client_secret) { "CLIENT_SECRET" }
  let(:opts) { {client_id: client_id, client_secret: client_secret} }
  let(:env) { described_class.new(**opts) }

  it "does not shows secrets in #inspect and #to_s methods" do
    expect(env.inspect).not_to include client_id
    expect(env.inspect).not_to include client_secret
    expect(env.to_s).not_to include client_id
    expect(env.to_s).not_to include client_secret
    expect(env).to be_frozen
  end

  context "with no live argument" do
    let(:opts) { {client_id: client_id, client_secret: client_secret} }

    it "constructs SANDBOX environment" do
      expect(env.client_id).to equal client_id
      expect(env.client_secret).to equal client_secret
      expect(env.sandbox?).to be true
      expect(env.live?).to be false
      expect(env.api_url).to eq "https://api-m.sandbox.paypal.com"
      expect(env.web_url).to eq "https://sandbox.paypal.com"
    end
  end

  context "with live:false argument" do
    let(:opts) { {client_id: client_id, client_secret: client_secret, live: false} }

    it "constructs SANDBOX environment" do
      expect(env.client_id).to equal client_id
      expect(env.client_secret).to equal client_secret
      expect(env.sandbox?).to be true
      expect(env.live?).to be false
      expect(env.api_url).to eq "https://api-m.sandbox.paypal.com"
      expect(env.web_url).to eq "https://sandbox.paypal.com"
    end
  end

  context "with live:true argument" do
    let(:opts) { {client_id: client_id, client_secret: client_secret, live: true} }

    it "constructs LIVE environment" do
      expect(env.client_id).to equal client_id
      expect(env.client_secret).to equal client_secret
      expect(env.sandbox?).to be false
      expect(env.live?).to be true
      expect(env.api_url).to eq "https://api-m.paypal.com"
      expect(env.web_url).to eq "https://paypal.com"
    end
  end

  describe "#api_uri?" do
    context "with sandbox environment" do
      it "accepts only sandbox PayPal API hosts over HTTPS" do
        expect(env.api_uri?(URI("https://api-m.sandbox.paypal.com/v1/foo"))).to be true
        expect(env.api_uri?(URI("https://api.sandbox.paypal.com/v1/foo"))).to be true
        expect(env.api_uri?(URI("https://API.SANDBOX.PAYPAL.COM/v1/foo"))).to be true

        expect(env.api_uri?(URI("https://api-m.paypal.com/v1/foo"))).to be false
        expect(env.api_uri?(URI("http://api-m.sandbox.paypal.com/v1/foo"))).to be false
        expect(env.api_uri?(URI("https://api-m.sandbox.paypal.com:8443/v1/foo"))).to be false
        expect(env.api_uri?(URI("https://api-m.sandbox.paypal.com.attacker.example/v1/foo"))).to be false
        expect(env.api_uri?(URI("https://attacker.example/v1/foo"))).to be false
        expect(env.api_uri?(URI("/v1/foo"))).to be false
      end
    end

    context "with live environment" do
      let(:opts) { {client_id: client_id, client_secret: client_secret, live: true} }

      it "accepts only live PayPal API hosts over HTTPS" do
        expect(env.api_uri?(URI("https://api-m.paypal.com/v1/foo"))).to be true
        expect(env.api_uri?(URI("https://api.paypal.com/v1/foo"))).to be true

        expect(env.api_uri?(URI("https://api-m.sandbox.paypal.com/v1/foo"))).to be false
        expect(env.api_uri?(URI("https://www.paypal.com/v1/foo"))).to be false
      end
    end
  end
end
