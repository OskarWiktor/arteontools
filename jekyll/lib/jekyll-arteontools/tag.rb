# frozen_string_literal: true

module Jekyll
  module ArteonTools
    # The Liquid tag. A mistake in it stops the build with the file name.
    #
    # @example In a page or a post
    #   {% arteontool px-to-rem %}
    #   {% arteontool contrast-checker lang:de theme:dark color:"#1d4ed8" border:true %}
    #   {% arteontool {{ page.tool }} %}
    class Tag < Liquid::Tag
      # One option: name:value, name="value" or name='value'.
      OPTION = /\A([a-z]+)\s*[:=]\s*(?:"([^"]*)"|'([^']*)'|([^\s"']+))\s*/i.freeze

      # @api private
      def initialize(tag_name, markup, tokens)
        super
        @markup = markup.strip
      end

      # @return [String] widget HTML
      def render(context)
        site = context.registers[:site]
        page = context.registers[:page] || {}
        slug, options = read_markup(Liquid::Template.parse(@markup).render(context))

        settings = site.config["arteontools"]
        default_credit = settings.is_a?(Hash) && settings["credit"] == true
        options["credit"] ||= default_credit.to_s

        Widget.new(slug, options, page["lang"] || site.config["lang"] || "en").to_html
      rescue OptionError => e
        raise OptionError, "arteontool in #{page && page["path"]}: #{e.message}"
      end

      private

      def read_markup(text)
        slug, rest = text.strip.split(/\s+/, 2)
        options = {}
        rest = rest.to_s
        until rest.empty?
          match = OPTION.match(rest)
          raise OptionError, "cannot read #{rest.inspect}, write options as name:value" unless match

          options[match[1].downcase] = match[2] || match[3] || match[4]
          rest = match.post_match
        end
        [slug.to_s.delete(%q("')), options]
      end
    end
  end
end
