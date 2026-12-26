require 'json'
require_relative 'contrast_color'

module Fastlane
  module Helper
    # Reads the named colors of an Xcode asset catalog.
    class AssetCatalogColors
      SPACES = { 'srgb' => :srgb, 'extended-srgb' => :srgb, 'display-p3' => :display_p3 }.freeze
      GRAY_SPACES = ['gray-gamma-22', 'extended-gray'].freeze

      # Returns { name => { light: ContrastColor, dark: ContrastColor or nil } }.
      # Color sets that cannot be read are left out and listed in skipped.
      def self.read(path, skipped: {})
        files = Dir.glob(File.join(path, '**', '*.colorset', 'Contents.json')).sort
        files.each_with_object({}) do |file, colors|
          name = File.basename(File.dirname(file), '.colorset')
          colors[name] = read_set(JSON.parse(File.read(file)))
        rescue JSON::ParserError, KeyError, ArgumentError => e
          skipped[name] = e.message
        end
      end

      def self.read_set(contents)
        universal = contents.fetch('colors').select { |entry| entry.fetch('idiom', 'universal') == 'universal' && entry['color'] }
        light = universal.find { |entry| appearance(entry) == :light } || universal.find { |entry| appearance(entry) == :any }
        dark = universal.find { |entry| appearance(entry) == :dark }
        raise ArgumentError, 'the color set has no universal color' if light.nil?

        { light: parse(light['color']), dark: dark && parse(dark['color']) }
      end
      private_class_method :read_set

      # High contrast variants are not used: the check is about the default look.
      def self.appearance(entry)
        appearances = Array(entry['appearances'])
        return :any if appearances.empty?
        return :other if appearances.any? { |item| item['appearance'] != 'luminosity' }

        appearances.first['value'] == 'dark' ? :dark : :light
      end
      private_class_method :appearance

      def self.parse(color)
        space = color['color-space']
        components = color['components']
        raise ArgumentError, 'a system color has no fixed value' if components.nil?

        alpha = number(components.fetch('alpha', '1.0'))
        if GRAY_SPACES.include?(space)
          return ContrastColor.new([number(components.fetch('white'))] * 3, alpha: alpha)
        end
        raise ArgumentError, "the color space #{space} is not supported" unless SPACES.key?(space)

        channels = %w[red green blue].map { |channel| number(components.fetch(channel)) }
        ContrastColor.new(channels, alpha: alpha, space: SPACES[space])
      end
      private_class_method :parse

      # Xcode writes a channel as "0xFF", as "255" or as "1.000".
      def self.number(text)
        case text.to_s
        when /\A0x\h{1,2}\z/i then text.hex / 255.0
        when /\A\d+\z/ then text.to_i / 255.0
        else Float(text)
        end
      end
      private_class_method :number
    end
  end
end
