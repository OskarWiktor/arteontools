# frozen_string_literal: true

require "jekyll"
require_relative "jekyll-arteontools/version"
require_relative "jekyll-arteontools/widget"
require_relative "jekyll-arteontools/tag"

Liquid::Template.register_tag("arteontool", Jekyll::ArteonTools::Tag)
