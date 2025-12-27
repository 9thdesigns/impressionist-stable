# frozen_string_literal: true

require 'timeout'
require 'net/http'
require 'nokogiri'
require 'set'

module Impressionist
  module Bots
    LIST_URL = "http://www.user-agents.org/allagents.xml"

    def self.consume
      Timeout.timeout(4) do
        response = Net::HTTP.get(URI.parse(LIST_URL))
        doc = Nokogiri::XML(response)
        list = []
        doc.xpath('//user-agent').each do |agent|
          type = agent.xpath("Type").text
          list << agent.xpath("String").text.gsub("&lt;", "<") if ["R", "S"].include?(type)
        end
        list
      end
    end

    def self.bot?(user_agent = nil)
      return false if user_agent.nil?

      ua_downcase = user_agent.downcase

      # Real browsers are not bots
      return false if real_browser?(ua_downcase)

      WILD_CARDS.any? { |wc| ua_downcase.include?(wc) } || LIST.include?(user_agent)
    end

    def self.real_browser?(ua)
      return false if ua.nil?
      return false unless ua.include?('mozilla/5.0')

      browser_engines = ['applewebkit/', 'gecko/', 'presto/', 'trident/']
      has_engine = browser_engines.any? { |engine| ua.include?(engine) }

      browser_identifiers = ['chrome/', 'safari/', 'firefox/', 'edg/', 'opr/', 'msie ', 'rv:11']
      has_browser = browser_identifiers.any? { |browser| ua.include?(browser) }

      has_engine && has_browser
    end

    WILD_CARDS = %w[bot crawler spider slurp scraper fetch nutch wget curl archiver transcoder].freeze

    LIST = Set.new([
      "Googlebot/2.1 (+http://www.google.com/bot.html)",
      "Googlebot-Image/1.0",
      "Bingbot/2.0",
      "msnbot/2.0b",
      "Slurp",
      "DuckDuckBot/1.0",
      "Baiduspider",
      "YandexBot/3.0",
      "facebookexternalhit/1.1",
      "Twitterbot",
      "LinkedInBot/1.0",
      "Applebot/0.1",
      "ia_archiver"
    ]).freeze
  end
end