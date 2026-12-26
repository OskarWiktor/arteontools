require_relative 'contrast_color'

module Fastlane
  module Helper
    # Compares pairs of colors with the WCAG 2 limits.
    class ContrastCheck
      LIMITS = {
        ['AA', false] => 4.5,
        ['AA', true] => 3.0,
        ['AAA', false] => 7.0,
        ['AAA', true] => 4.5
      }.freeze

      def self.limit(level, large_text)
        LIMITS.fetch([level.to_s.upcase, large_text])
      end

      def initialize(colors, limit)
        @colors = colors
        @limit = limit
      end

      # Returns one hash for each pair, or two when a color has a dark variant.
      def results(pairs)
        pairs.flat_map do |text, backgrounds|
          Array(backgrounds).flat_map { |background| compare(text.to_s, background.to_s) }
        end
      end

      private

      def compare(text, background)
        front = find(text)
        back = find(background)
        modes = front[:dark] || back[:dark] ? [:light, :dark] : [:light]
        modes.map do |mode|
          front_color = front[mode] || front[:light]
          back_color = back[mode] || back[:light]
          raise ArgumentError, "#{front_color.nil? ? text : background} has no light color" if front_color.nil? || back_color.nil?
          raise ArgumentError, "The background #{background} is translucent, so its contrast depends on what is behind it" unless back_color.opaque?

          ratio = front_color.contrast_with(back_color)
          # Rounding up could show 4.50 for a pair that fails.
          { text: text, background: background, mode: mode, ratio: (ratio * 100 + 1e-6).floor / 100.0, passed: ratio >= @limit }
        end
      end

      def find(name)
        return @colors[name] if @colors.key?(name)

        color = ContrastColor.from_hex(name)
        raise ArgumentError, "There is no color named #{name}. Use a name from your project or a value such as #1A73E8" if color.nil?

        { light: color, dark: nil }
      end
    end
  end
end
