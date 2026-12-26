with Ada.Numerics.Long_Elementary_Functions;
with Ada.Strings.Fixed;

package body Designcalc is

   use Ada.Numerics.Long_Elementary_Functions;

   Maximum : constant Long_Float := 1.0E6;

   function Hex_Digit (C : Character) return Natural is
   begin
      case C is
         when '0' .. '9' =>
            return Character'Pos (C) - Character'Pos ('0');
         when 'a' .. 'f' =>
            return Character'Pos (C) - Character'Pos ('a') + 10;
         when 'A' .. 'F' =>
            return Character'Pos (C) - Character'Pos ('A') + 10;
         when others => raise Invalid_Color;
      end case;
   end Hex_Digit;

   function To_Color (Text : String) return Color is
      Trimmed : constant String :=
        Ada.Strings.Fixed.Trim (Text, Ada.Strings.Both);
      First   : Positive := Trimmed'First;
   begin
      if Trimmed'Length > 0 and then Trimmed (First) = '#' then
         First := First + 1;
      end if;
      declare
         Hex : constant String := Trimmed (First .. Trimmed'Last);
         function Pair (I : Positive) return Channel is
           (Channel (Hex_Digit (Hex (I)) * 16 + Hex_Digit (Hex (I + 1))));
         function Single (I : Positive) return Channel is
           (Channel (Hex_Digit (Hex (I)) * 17));
      begin
         if Hex'Length = 6 then
            return (Pair (Hex'First), Pair (Hex'First + 2),
                    Pair (Hex'First + 4));
         elsif Hex'Length = 3 then
            return (Single (Hex'First), Single (Hex'First + 1),
                    Single (Hex'First + 2));
         else
            raise Invalid_Color;
         end if;
      end;
   end To_Color;

   function Linear (C : Channel) return Long_Float is
      V : constant Long_Float := Long_Float (C) / 255.0;
   begin
      if V <= 0.04045 then
         return V / 12.92;
      else
         return ((V + 0.055) / 1.055) ** 2.4;
      end if;
   end Linear;

   function Luminance (C : Color) return Long_Float is
     (0.2126 * Linear (C.Red) + 0.7152 * Linear (C.Green)
      + 0.0722 * Linear (C.Blue));

   function Contrast_Ratio (First, Second : Color) return Long_Float is
      A : constant Long_Float := Luminance (First) + 0.05;
      B : constant Long_Float := Luminance (Second) + 0.05;
   begin
      return Long_Float'Max (A, B) / Long_Float'Min (A, B);
   end Contrast_Ratio;

   function Pick (Ratio, For_AA, For_AAA : Long_Float) return Level is
     (if Ratio >= For_AAA then AAA elsif Ratio >= For_AA then AA else Fail);

   function Normal_Text_Level (Ratio : Long_Float) return Level is
     (Pick (Ratio, 4.5, 7.0));

   function Large_Text_Level (Ratio : Long_Float) return Level is
     (Pick (Ratio, 3.0, 4.5));

   function Format_Ratio (Ratio : Long_Float) return String is
      Cut   : constant Natural :=
        Natural (Long_Float'Floor (Ratio * 100.0 + 1.0E-4));
      Whole : constant String := Natural'Image (Cut / 100);
      Part  : constant String := Natural'Image (100 + Cut mod 100);
   begin
      return Whole (Whole'First + 1 .. Whole'Last) & "."
        & Part (Part'Last - 1 .. Part'Last) & ":1";
   end Format_Ratio;

   procedure Check (Value : Long_Float) is
   begin
      if not Value'Valid or else Value <= 0.0 or else Value > Maximum then
         raise Invalid_Value;
      end if;
   end Check;

   function Millimeters (U : Unit) return Long_Float is
     (case U is
         when Millimeter => 1.0,
         when Centimeter => 10.0,
         when Inch       => 25.4,
         when Point      => 25.4 / 72.0);

   function Print_Pixels
     (Width, Height : Long_Float; In_Unit : Unit; DPI : Long_Float)
      return Pixel_Size
   is
   begin
      Check (Width);
      Check (Height);
      Check (DPI);
      declare
         Factor : constant Long_Float := Millimeters (In_Unit) / 25.4 * DPI;
         W      : constant Long_Float := Long_Float'Rounding (Width * Factor);
         H      : constant Long_Float := Long_Float'Rounding (Height * Factor);
      begin
         if W < 1.0 or else H < 1.0 then
            raise Invalid_Value;
         end if;
         return (Positive (W), Positive (H));
      end;
   end Print_Pixels;

   function Print_Size
     (Width, Height : Long_Float; DPI : Long_Float;
      In_Unit : Unit := Centimeter) return Length_Size
   is
   begin
      Check (Width);
      Check (Height);
      Check (DPI);
      declare
         Factor : constant Long_Float := 25.4 / Millimeters (In_Unit) / DPI;
      begin
         return (Width * Factor, Height * Factor);
      end;
   end Print_Size;

   function Px_To_Rem (Pixels : Long_Float; Base : Long_Float := 16.0)
      return Long_Float is
   begin
      Check (Pixels);
      Check (Base);
      return Pixels / Base;
   end Px_To_Rem;

end Designcalc;
