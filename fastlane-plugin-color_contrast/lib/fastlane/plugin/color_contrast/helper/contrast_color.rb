module Fastlane
  module Helper
    # A color kept as gamma-encoded red, green and blue from 0 to 1, plus alpha.
    class ContrastColor
      LUMINANCE_WEIGHTS = {
        srgb: [0.2126, 0.7152, 0.0722],
        display_p3: [0.2289745641, 0.6917385218, 0.0792869141]
      }.freeze

      attr_reader :channels, :alpha, :space

      def initialize(channels, alpha: 1.0, space: :srgb)
        @channels = channels.map { |channel| channel.clamp(0.0, 1.0) }
        @alpha = alpha.clamp(0.0, 1.0)
        @space = space
      end

      # Accepts #RGB and #RRGGBB. With alpha_first it also accepts the Android
      # forms #ARGB and #AARRGGBB. Returns nil for anything else.
      def self.from_hex(text, alpha_first: false)
        digits = text.to_s.strip[/\A#(\h+)\z/, 1]
        return nil if digits.nil?

        digits = digits.chars.map { |digit| digit * 2 }.join if [3, 4].include?(digits.length)
        return nil unless digits.length == 6 || (alpha_first && digits.length == 8)

        values = digits.scan(/../).map { |pair| pair.hex / 255.0 }
        alpha = values.length == 4 ? values.shift : 1.0
        new(values, alpha: alpha)
      end

      def opaque?
        alpha >= 1.0
      end

      def luminance
        linear = channels.map { |channel| channel <= 0.04045 ? channel / 12.92 : ((channel + 0.055) / 1.055)**2.4 }
        linear.zip(LUMINANCE_WEIGHTS.fetch(space)).sum { |channel, weight| channel * weight }
      end

      # Draws a translucent color over an opaque one, the way the screen does.
      def over(background)
        return self if opaque?

        mixed = channels.zip(background.channels).map { |front, back| (front * alpha) + (back * (1 - alpha)) }
        self.class.new(mixed, space: space)
      end

      def contrast_with(background)
        lighter, darker = [over(background).luminance, background.luminance].minmax.reverse
        (lighter + 0.05) / (darker + 0.05)
      end
    end
  end
end
