--  Calculators for graphics and web design: WCAG contrast of two colors,
--  print sizes in pixels and back, and pixels in rem. The formulas match the
--  calculators on https://arteontools.com. MIT licence.

package Designcalc is

   type Channel is range 0 .. 255;

   type Color is record
      Red, Green, Blue : Channel;
   end record;

   Invalid_Color : exception;
   --  Raised by To_Color for text that is not a color.

   Invalid_Value : exception;
   --  Raised for numbers that are not finite, not above 0 or above 1e6,
   --  and for prints smaller than one pixel.

   function To_Color (Text : String) return Color;
   --  Reads "#1d4ed8", "1D4ED8" and the short form "fff". Spaces around the
   --  text are ignored.

   function Contrast_Ratio (First, Second : Color) return Long_Float;
   --  WCAG 2 contrast ratio from 1 to 21. The order does not matter.

   type Level is (Fail, AA, AAA);

   function Normal_Text_Level (Ratio : Long_Float) return Level;
   --  4.5:1 for AA and 7:1 for AAA.

   function Large_Text_Level (Ratio : Long_Float) return Level;
   --  3:1 for AA and 4.5:1 for AAA (at least 24 px, or 18.66 px in bold).

   function Format_Ratio (Ratio : Long_Float) return String;
   --  "4.54:1". Cut to two decimals, not rounded, so a failing pair never
   --  shows 4.50:1.

   type Unit is (Millimeter, Centimeter, Inch, Point);

   type Pixel_Size is record
      Width, Height : Positive;
   end record;

   function Print_Pixels
     (Width, Height : Long_Float; In_Unit : Unit; DPI : Long_Float)
      return Pixel_Size;
   --  Whole pixels that a print needs at DPI dots per inch.

   type Length_Size is record
      Width, Height : Long_Float;
   end record;

   function Print_Size
     (Width, Height : Long_Float; DPI : Long_Float;
      In_Unit : Unit := Centimeter) return Length_Size;
   --  Print size of an image of Width x Height pixels, not rounded.

   function Px_To_Rem (Pixels : Long_Float; Base : Long_Float := 16.0)
      return Long_Float;
   --  Pixels in rem. Base is the root font size, 16 px in browsers.

end Designcalc;
