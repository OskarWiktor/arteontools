# frozen_string_literal: true

require "cgi"
require "json"
require "uri"

module Jekyll
  module ArteonTools
    # Raised for an unknown tool, language, option name or option value.
    class OptionError < StandardError; end

    # Builds the HTML of one widget: an iframe with a tool from
    # https://arteontools.com and, when the +credit+ option is on, a line with
    # a link to the tool page.
    #
    # @example
    #   Jekyll::ArteonTools::Widget.new("px-to-rem", { "theme" => "dark" }, "de").to_html
    class Widget
      # Address the tools are loaded from.
      ORIGIN = "https://arteontools.com"
      # Allowed starting heights in pixels.
      HEIGHTS = (200..3000).freeze
      # Options with a fixed list of values. The first value is the default.
      CHOICES = {
        "theme" => %w[light dark auto],
        "color" => %w[default blue violet red orange pink graphite],
        "corners" => %w[rounded square],
        "text" => %w[normal large],
      }.freeze
      # Names of all options.
      OPTIONS = (CHOICES.keys + %w[lang border height credit]).freeze

      class << self
        # @return [Hash] language code => { "credit" => String, "tools" => { slug => [title, path] } }
        def catalog
          @catalog ||= JSON.parse(File.read(File.join(__dir__, "catalog.json"), :encoding => "UTF-8"))["locales"]
            .transform_values do |locale|
              tools = locale["tools"].to_h { |slug, title, path| [slug, [title, path]] }
              { "credit" => locale["credit"], "tools" => tools }
            end
        end
      end

      # @return [String] language the tool is shown in
      attr_reader :lang

      # @param slug [String] tool name, the last part of the widget address on https://arteontools.com/widgets
      # @param options [Hash<String, String>] see {OPTIONS}
      # @param page_lang [String] used when +lang+ is missing or has no such tool; English comes last
      # @raise [OptionError]
      def initialize(slug, options = {}, page_lang = "en")
        @slug = slug.to_s.strip.downcase
        @options = options.to_h { |name, value| [name.to_s, value.to_s.strip.downcase] }
        unknown = @options.keys - OPTIONS
        raise OptionError, "unknown option #{unknown.first.inspect}, use one of #{OPTIONS.join(", ")}" if unknown.any?

        @lang = pick_lang(page_lang)
        @query = CHOICES.filter_map { |name, values| choice(name, values) }.sort
        @height = height
        @border = flag("border")
        @credit = flag("credit")
      end

      # @return [String] address of the tool for an iframe
      def src
        address = "#{ORIGIN}/embed/#{lang}/#{@slug}"
        @query.empty? ? address : "#{address}?#{URI.encode_www_form(@query)}"
      end

      # @return [String] escaped HTML
      def to_html
        title, path = self.class.catalog[lang]["tools"][@slug]
        <<~HTML.strip
          <div class="arteon-tools-widget" lang="#{lang}" dir="#{lang == "ar" ? "rtl" : "ltr"}">
          <iframe src="#{h(src)}" title="#{h(title)}" data-arteon-embed loading="lazy" allow="clipboard-write" style="#{style}"></iframe>
          #{credit_line(path)}<script src="#{ORIGIN}/embed.js" defer></script>
          </div>
        HTML
      end

      private

      def h(text)
        CGI.escapeHTML(text)
      end

      def pick_lang(page_lang)
        asked = @options["lang"].to_s
        raise OptionError, "unknown language #{asked.inspect}" unless asked.empty? || self.class.catalog.key?(asked)

        found = [asked, page_lang.to_s.downcase[0, 2], "en"].find do |code|
          self.class.catalog.dig(code, "tools", @slug)
        end
        found || raise(OptionError, "unknown tool #{@slug.inspect}, the names are on #{ORIGIN}/widgets")
      end

      def choice(name, values)
        value = @options.fetch(name, values.first)
        return [name, value.delete_prefix("#")] if name == "color" && value.match?(/\A#?\h{6}\z/)
        raise OptionError, "#{name} #{value.inspect}, use one of #{values.join(", ")}" unless values.include?(value)

        [name, value] unless value == values.first
      end

      def height
        value = @options.fetch("height", "640")
        number = value.match?(/\A\d+\z/) ? value.to_i : 0
        return number if HEIGHTS.cover?(number)

        raise OptionError, "height #{value.inspect}, use a number from #{HEIGHTS.min} to #{HEIGHTS.max}"
      end

      def flag(name)
        value = @options.fetch(name, "false")
        raise OptionError, "#{name} #{value.inspect}, use true or false" unless %w[true false].include?(value)

        value == "true"
      end

      def style
        rules = ["display:block", "width:#{@border ? "calc(100% - 2px)" : "100%"}", "height:#{@height}px"]
        return (rules << "border:0").join(";") unless @border

        radius = @query.include?(%w[corners square]) ? "0" : "12px"
        (rules << "border:1px solid #c9ccc2" << "border-radius:#{radius}").join(";")
      end

      def credit_line(path)
        return "" unless @credit

        before, after = self.class.catalog[lang]["credit"].split("{brand}", 2)
        link = %(<a href="#{h(ORIGIN + path)}">ArteonTools</a>)
        %(<p class="arteon-tools-widget-credit" style="margin:8px 0 0;font-size:14px">#{h(before)}#{link}#{h(after.to_s)}</p>\n)
      end
    end
  end
end
