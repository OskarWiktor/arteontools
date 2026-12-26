using DesignCalc
using Test

@testset "DesignCalc" begin
    @testset "contrast" begin
        @test contrast_ratio("#000000", "#ffffff") ≈ 21
        @test contrast_ratio("fff", "#FFFFFF") ≈ 1
        @test format_ratio(contrast_ratio("#767676", "#ffffff")) == "4.54:1"
        @test format_ratio(contrast_ratio("#ffffff", "#1d4ed8")) == "6.70:1"
        @test format_ratio(21.0) == "21.00:1"
        @test contrast_ratio([0, 0, 0], "fff") ≈ contrast_ratio("fff", (0, 0, 0))
        @test contrast_ratio(" #abc ", "aabbcc") ≈ 1
        @test contrast_level("#ffffff", "#1d4ed8") == (normal = "AA", large = "AAA")
        @test contrast_level("#777777", "#ffffff") == (normal = "fail", large = "AA")
        for bad in ("", "#", "#12345", "red", "#ggg", "１２３", "#fé0")
            @test_throws ArgumentError contrast_ratio(bad, "#fff")
        end
        @test_throws ArgumentError contrast_ratio([256, 0, 0], "#fff")
        @test_throws ArgumentError contrast_ratio([1, 2], "#fff")
        @test_throws ArgumentError contrast_ratio(123, "#fff")
        @test_throws ArgumentError contrast_ratio(nothing, "#fff")
    end
    @testset "print" begin
        @test print_pixels(21, 29.7, "cm", 300) == (2480, 3508)
        @test print_pixels(210, 297, "MM", 300) == (2480, 3508)
        @test print_pixels(8.5, 11, "in", 300) == (2550, 3300)
        @test print_pixels(72, 72, "pt", 96) == (96, 96)
        @test print_pixels("29,7", "21", " cm ", "300") == (3508, 2480)
        @test print_pixels(85, 55, "mm", 300) == (1004, 650)
        @test all(print_size(3000, 2000, 300) .≈ (25.4, 2000 / 300 * 2.54))
        @test all(print_size(3000, 2000, 300, "in") .≈ (10, 2000 / 300))
        @test_throws ArgumentError print_pixels(21, 29.7, "px", 300)
        @test_throws ArgumentError print_pixels(-21, 29.7, "cm", 300)
        @test_throws ArgumentError print_pixels(21, "abc", "cm", 300)
        @test_throws ArgumentError print_pixels(21, 29.7, "cm", Inf)
        @test_throws ArgumentError print_pixels(21, 29.7, "cm", NaN)
        @test_throws ArgumentError print_pixels(21, 29.7, "cm", 2e6)
        @test_throws ArgumentError print_pixels(21, 29.7, "cm", true)
        @test_throws ArgumentError print_pixels([21, 1], 29.7, "cm", 300)
        @test_throws ArgumentError print_pixels(0.001, 0.001, "mm", 1)
        @test_throws ArgumentError print_size(3000, 2000, 0)
    end
    @testset "rem" begin
        @test px_to_rem(16) == 1
        @test px_to_rem(18) == 1.125
        @test px_to_rem(15, 10) == 1.5
        @test px_to_rem("18,5") == 18.5 / 16
        @test_throws ArgumentError px_to_rem(0)
        @test_throws ArgumentError px_to_rem("16px")
        @test_throws ArgumentError px_to_rem(16, -1)
    end
end
