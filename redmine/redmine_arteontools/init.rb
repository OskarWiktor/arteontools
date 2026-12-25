# frozen_string_literal: true

Redmine::Plugin.register :redmine_arteontools do
  name "ArteonTools"
  author "ArteonTools"
  description "Wiki macro that shows a free tool from arteontools.com, such as a unit converter or a contrast checker"
  version "1.0.0"
  url "https://arteontools.com/widgets"
  author_url "https://arteontools.com"
  requires_redmine version_or_higher: "6.0"
end

Redmine::WikiFormatting::Macros.register do
  desc "Shows a free tool from arteontools.com. The names are on https://arteontools.com/widgets. Examples:\n\n" \
       "{{arteontool(px-to-rem)}}\n" \
       "{{arteontool(contrast-checker, lang=de, theme=dark, color=1a73e8, border=true)}}\n\n" \
       "Options: lang, theme (light, dark, auto), color (default, blue, violet, red, orange, pink, graphite or a code), " \
       "corners (rounded, square), text (normal, large), border (true, false), credit (true, false), height (200 to 3000)"
  macro :arteontool do |_obj, args|
    slug, *pairs = args.map { |arg| arg.strip }
    options = pairs.to_h do |pair|
      name, value = pair.split("=", 2)
      raise "use name=value instead of #{pair.inspect}" if value.nil?

      [name.strip.downcase, value]
    end

    begin
      RedmineArteontools::Widget.new(slug, options, current_language.to_s).to_html.html_safe
    rescue RedmineArteontools::Widget::OptionError => e
      raise e.message
    end
  end
end
