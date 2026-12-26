with Ada.Text_IO;  use Ada.Text_IO;
with Ada.Command_Line;
with Designcalc;   use Designcalc;
with Interfaces;
with Ada.Unchecked_Conversion;

procedure Tests is
   Failures : Natural := 0;
   Count    : Natural := 0;

   procedure Expect (Condition : Boolean; Name : String) is
   begin
      Count := Count + 1;
      if not Condition then
         Failures := Failures + 1;
         Put_Line ("FAIL: " & Name);
      end if;
   end Expect;

   function Near (A, B : Long_Float) return Boolean is
     (abs (A - B) < 1.0E-9);

   function Ratio (A, B : String) return String is
     (Format_Ratio (Contrast_Ratio (To_Color (A), To_Color (B))));

   function Rejects_Color (Text : String) return Boolean is
      C : Color;
      pragma Unreferenced (C);
   begin
      C := To_Color (Text);
      return False;
   exception
      when Invalid_Color => return True;
   end Rejects_Color;

   function Rejects_Rem (Pixels : Long_Float) return Boolean is
      R : Long_Float;
      pragma Unreferenced (R);
   begin
      R := Px_To_Rem (Pixels);
      return False;
   exception
      when Invalid_Value | Constraint_Error => return True;
   end Rejects_Rem;

   function Rejects_Pixels (W : Long_Float; DPI : Long_Float) return Boolean is
      S : Pixel_Size;
      pragma Unreferenced (S);
   begin
      S := Print_Pixels (W, W, Millimeter, DPI);
      return False;
   exception
      when Invalid_Value | Constraint_Error => return True;
   end Rejects_Pixels;

   function To_Float is new Ada.Unchecked_Conversion
     (Interfaces.Unsigned_64, Long_Float);
   --  Built from bits, because Ada does not let arithmetic produce them.
   NaN : constant Interfaces.Unsigned_64 := 16#7FF8_0000_0000_0000#;
   Inf : constant Interfaces.Unsigned_64 := 16#7FF0_0000_0000_0000#;

   --  With validity checks on, the bad value itself raises Constraint_Error,
   --  so the conversion happens inside the handler.
   function Rejects_Bits (Bits : Interfaces.Unsigned_64) return Boolean is
   begin
      return Rejects_Rem (To_Float (Bits))
        and then Rejects_Pixels (10.0, To_Float (Bits));
   exception
      when Constraint_Error => return True;
   end Rejects_Bits;
begin
   Expect (To_Color ("#1d4ed8") = (29, 78, 216), "hex color");
   Expect (To_Color (" FFF ") = (255, 255, 255), "short color");
   Expect (Rejects_Color (""), "empty color");
   Expect (Rejects_Color ("#"), "only hash");
   Expect (Rejects_Color ("#12345"), "five digits");
   Expect (Rejects_Color ("red"), "color name");
   Expect (Rejects_Color ("#ggg"), "not hex");
   Expect (Rejects_Color ("#ff ff0"), "space inside");

   Expect (Ratio ("#000000", "#ffffff") = "21.00:1", "black on white");
   Expect (Ratio ("fff", "fff") = "1.00:1", "same color");
   Expect (Ratio ("#767676", "#ffffff") = "4.54:1", "grey passes");
   Expect (Ratio ("#ffffff", "#1d4ed8") = "6.70:1", "blue");
   Expect (Near (Contrast_Ratio (To_Color ("abc"), To_Color ("123")),
                 Contrast_Ratio (To_Color ("123"), To_Color ("abc"))),
           "order");
   declare
      R : constant Long_Float :=
        Contrast_Ratio (To_Color ("#777777"), To_Color ("#ffffff"));
   begin
      Expect (Normal_Text_Level (R) = Fail, "777 normal fail");
      Expect (Large_Text_Level (R) = AA, "777 large AA");
   end;
   Expect (Normal_Text_Level (6.7) = AA
           and then Large_Text_Level (6.7) = AAA,
           "levels");

   Expect (Print_Pixels (21.0, 29.7, Centimeter, 300.0) = (2480, 3508), "A4");
   Expect (Print_Pixels (8.5, 11.0, Inch, 300.0) = (2550, 3300), "Letter");
   Expect (Print_Pixels (72.0, 72.0, Point, 96.0) = (96, 96), "points");
   Expect (Print_Pixels (85.0, 55.0, Millimeter, 300.0) = (1004, 650), "card");
   declare
      S : constant Length_Size := Print_Size (3000.0, 2000.0, 300.0, Inch);
   begin
      Expect (Near (S.Width, 10.0)
              and then Near (S.Height, 2000.0 / 300.0),
              "print size in inches");
   end;
   Expect (Near (Print_Size (3000.0, 2000.0, 300.0).Width, 25.4), "cm");
   Expect (Px_To_Rem (18.0) = 1.125, "rem");
   Expect (Px_To_Rem (15.0, 10.0) = 1.5, "rem base");
   Expect (Rejects_Rem (0.0), "zero");
   Expect (Rejects_Rem (-1.0), "negative");
   Expect (Rejects_Bits (NaN), "NaN");
   Expect (Rejects_Bits (Inf), "infinity");
   Expect (Rejects_Rem (2.0E6), "too large");
   Expect (Rejects_Pixels (0.001, 1.0), "smaller than a pixel");

   Put_Line (Natural'Image (Count - Failures) & " of" & Natural'Image (Count)
             & " tests passed");
   if Failures > 0 then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Tests;
