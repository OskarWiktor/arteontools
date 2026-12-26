lib = File.expand_path("lib", __dir__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require 'fastlane/plugin/color_contrast/version'

Gem::Specification.new do |spec|
  spec.name          = 'fastlane-plugin-color_contrast'
  spec.version       = Fastlane::ColorContrast::VERSION
  spec.author        = 'ArteonTools'
  spec.email         = 'contact@arteontools.com'

  spec.summary       = 'Check that the text colors of your iOS and Android app are readable (WCAG 2 contrast)'
  spec.description   = 'A fastlane action that reads named colors from an Xcode asset catalog or from Android color resources, in light and dark mode, and stops the lane when text would be too hard to read.'
  spec.homepage      = 'https://arteontools.com/colours/palettes-contrast/color-contrast-checker'
  spec.license       = 'MIT'
  spec.metadata      = {
    'homepage_uri' => spec.homepage,
    'source_code_uri' => 'https://github.com/OskarWiktor/arteontools/tree/main/fastlane-plugin-color_contrast',
    'bug_tracker_uri' => 'https://github.com/OskarWiktor/arteontools/issues'
  }

  spec.files         = Dir.chdir(__dir__) { Dir['lib/**/*'] + %w[README.md LICENSE] }
  spec.require_paths = ['lib']
  spec.required_ruby_version = '>= 2.7'

  spec.add_dependency 'rexml', '~> 3.2'
end
