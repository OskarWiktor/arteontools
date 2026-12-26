$LOAD_PATH.unshift(File.expand_path('../lib', __dir__))

require 'fileutils'
require 'tmpdir'
require 'fastlane'
require 'fastlane/plugin/color_contrast'

Fastlane.load_actions
