require 'fastlane/action'
require 'terminal-table'
require_relative '../helper/asset_catalog_colors'
require_relative '../helper/android_colors'
require_relative '../helper/contrast_check'

module Fastlane
  module Actions
    module SharedValues
      COLOR_CONTRAST_RESULTS = :COLOR_CONTRAST_RESULTS
    end

    class CheckColorContrastAction < Action
      def self.run(params)
        UI.user_error!("Give at least one pair of colors in 'pairs'") if params[:pairs].empty?

        limit = Helper::ContrastCheck.limit(params[:level], params[:large_text])
        results = check(params, limit)
        Actions.lane_context[SharedValues::COLOR_CONTRAST_RESULTS] = results
        print_table(results, limit)

        failed = results.reject { |result| result[:passed] }
        if failed.empty?
          UI.success("Every color pair reaches #{limit}:1 (checked: #{results.length})")
        else
          message = "Color pairs below #{limit}:1: #{failed.length} of #{results.length}"
          params[:fail_lane] ? UI.user_error!(message) : UI.important(message)
        end
        results
      end

      def self.check(params, limit)
        skipped = {}
        colors = {}
        colors.merge!(Helper::AssetCatalogColors.read(params[:asset_catalog], skipped: skipped)) if params[:asset_catalog]
        colors.merge!(Helper::AndroidColors.read(params[:android_res], skipped: skipped)) if params[:android_res]
        warn_about_skipped(skipped, params[:pairs])
        Helper::ContrastCheck.new(colors, limit).results(params[:pairs])
      rescue ArgumentError => e
        UI.user_error!(e.message)
      end
      private_class_method :check

      def self.warn_about_skipped(skipped, pairs)
        used = pairs.to_a.flatten.map(&:to_s)
        skipped.slice(*used).each { |name, reason| UI.important("#{name} was not read: #{reason}") }
      end
      private_class_method :warn_about_skipped

      def self.print_table(results, limit)
        rows = results.map do |result|
          status = result[:passed] ? 'pass'.green : 'FAIL'.red
          [result[:text], result[:background], result[:mode], format('%.2f:1', result[:ratio]), status]
        end
        UI.message("\n#{Terminal::Table.new(title: "Color contrast, at least #{limit}:1", headings: %w[Text Background Mode Contrast Result], rows: rows)}")
      end
      private_class_method :print_table

      def self.description
        "Check that the text colors of your iOS and Android app are readable (WCAG 2 contrast)"
      end

      def self.details
        "Reads named colors from an Xcode asset catalog or from Android color resources, in light and dark mode, " \
          "measures the contrast of the pairs you list and stops the lane when a pair is too hard to read."
      end

      def self.authors
        ["ArteonTools"]
      end

      def self.return_value
        "An array with one hash for each checked pair: :text, :background, :mode, :ratio and :passed"
      end

      def self.return_type
        :array_of_hashes
      end

      def self.output
        [['COLOR_CONTRAST_RESULTS', 'The checked pairs with their contrast']]
      end

      def self.available_options
        [
          FastlaneCore::ConfigItem.new(key: :pairs,
                                       description: "Text colors with the background, or an array of backgrounds, they appear on. Use names from your project or #RRGGBB values",
                                       type: Hash),
          FastlaneCore::ConfigItem.new(key: :asset_catalog,
                                       env_name: "COLOR_CONTRAST_ASSET_CATALOG",
                                       description: "Path to the .xcassets folder with your color sets",
                                       optional: true,
                                       type: String,
                                       verify_block: proc { |value| UI.user_error!("There is no asset catalog at #{value}") unless File.directory?(value) }),
          FastlaneCore::ConfigItem.new(key: :android_res,
                                       env_name: "COLOR_CONTRAST_ANDROID_RES",
                                       description: "Path to the Android res folder, such as app/src/main/res",
                                       optional: true,
                                       type: String,
                                       verify_block: proc { |value| UI.user_error!("There is no res folder at #{value}") unless File.directory?(value) }),
          FastlaneCore::ConfigItem.new(key: :level,
                                       env_name: "COLOR_CONTRAST_LEVEL",
                                       description: "WCAG level, AA or AAA",
                                       default_value: "AA",
                                       type: String,
                                       verify_block: proc { |value| UI.user_error!("The level has to be AA or AAA, not #{value}") unless %w[AA AAA].include?(value.upcase) }),
          FastlaneCore::ConfigItem.new(key: :large_text,
                                       env_name: "COLOR_CONTRAST_LARGE_TEXT",
                                       description: "Use the lower limit for large text",
                                       default_value: false,
                                       type: Boolean),
          FastlaneCore::ConfigItem.new(key: :fail_lane,
                                       env_name: "COLOR_CONTRAST_FAIL_LANE",
                                       description: "Stop the lane when a pair is below the limit",
                                       default_value: true,
                                       type: Boolean)
        ]
      end

      def self.example_code
        [
          'check_color_contrast(
            asset_catalog: "App/Assets.xcassets",
            pairs: {
              "TextPrimary" => ["Background", "Card"],
              "#FFFFFF" => "Accent"
            }
          )',
          'check_color_contrast(
            android_res: "app/src/main/res",
            level: "AAA",
            pairs: { "text_primary" => "background" }
          )'
        ]
      end

      def self.category
        :testing
      end

      def self.is_supported?(platform)
        [:ios, :mac, :android].include?(platform)
      end
    end
  end
end
