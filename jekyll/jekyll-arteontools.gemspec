# frozen_string_literal: true

require_relative "lib/jekyll-arteontools/version"

Gem::Specification.new do |spec|
  spec.name = "jekyll-arteontools"
  spec.version = Jekyll::ArteonTools::VERSION
  spec.authors = ["Arteon"]
  spec.email = ["contact@arteontools.com"]
  spec.summary = "Free converters, calculators and design tools from ArteonTools as a Jekyll tag"
  spec.description = "Adds the arteontool Liquid tag, which puts one of more than 300 free tools from arteontools.com on a page: unit converters, a px to rem calculator, a color contrast checker, a word counter and more, in up to 18 languages."
  spec.homepage = "https://arteontools.com/widgets"
  spec.license = "MIT"
  spec.metadata = {
    "homepage_uri" => spec.homepage,
    "source_code_uri" => "https://github.com/OskarWiktor/arteontools/tree/main/jekyll",
    "bug_tracker_uri" => "https://github.com/OskarWiktor/arteontools/issues",
    "rubygems_mfa_required" => "true",
  }
  spec.files = Dir.chdir(__dir__) { Dir["lib/**/*", "README.md", "LICENSE"] }
  spec.require_paths = ["lib"]
  spec.required_ruby_version = ">= 2.7"
  spec.add_dependency "jekyll", ">= 3.9", "< 5.0"
end
