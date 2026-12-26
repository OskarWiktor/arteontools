require 'rexml/document'
require_relative 'contrast_color'

module Fastlane
  module Helper
    # Reads the color resources of an Android res folder.
    class AndroidColors
      # Returns { name => { light: ContrastColor, dark: ContrastColor or nil } }.
      # Colors that cannot be read are left out and listed in skipped.
      def self.read(path, skipped: {})
        light = raw_values(File.join(path, 'values'))
        night = raw_values(File.join(path, 'values-night'))
        both = light.merge(night)

        both.keys.each_with_object({}) do |name, colors|
          day_color = resolve(name, light)
          night_color = resolve(name, both)
          if day_color.nil? && night_color.nil?
            skipped[name] = "#{both[name]} is not a color value"
            next
          end
          changed = night_color && !same?(day_color, night_color)
          colors[name] = { light: day_color, dark: changed ? night_color : nil }
        end
      end

      def self.raw_values(folder)
        Dir.glob(File.join(folder, '*.xml')).sort.each_with_object({}) do |file, values|
          document = REXML::Document.new(File.read(file))
          document.elements.each('resources/color | resources/item[@type="color"]') do |element|
            values[element.attributes['name']] = element.text.to_s.strip
          end
        end
      end
      private_class_method :raw_values

      # Follows references such as @color/brand and stops when they form a loop.
      def self.resolve(name, values)
        visited = []
        while values.key?(name) && !visited.include?(name)
          visited << name
          reference = values[name][%r{\A@color/([\w.]+)\z}, 1]
          return ContrastColor.from_hex(values[name], alpha_first: true) if reference.nil?

          name = reference
        end
        nil
      end
      private_class_method :resolve

      def self.same?(first, second)
        !first.nil? && first.channels == second.channels && first.alpha == second.alpha
      end
      private_class_method :same?
    end
  end
end
