{ Contrast between two colors according to WCAG 2.
  https://arteontools.com/colours/palettes-contrast/color-contrast-checker
  MIT License, see LICENSE. }
unit ColorContrast;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}

interface

const
  { TColor values of clBlack and clWhite, so the unit needs no VCL or LCL. }
  ccBlack = $00000000;
  ccWhite = $00FFFFFF;

  ccNormalText = 4.5;
  ccLargeText = 3.0;

{ Colors use the TColor layout $00BBGGRR. Convert system colors such as
  clBtnFace with ColorToRGB from Graphics first. }
function RelativeLuminance(Color: Integer): Double;
function ContrastRatio(First, Second: Integer): Double;

{ Returns black or white, whichever has the higher contrast. }
function ReadableTextColor(Background: Integer): Integer;

{ Level AA: 4.5 for normal text, 3 for large text. }
function PassesAA(Text, Background: Integer; LargeText: Boolean = False): Boolean;

{ Accepts #RGB and #RRGGBB, with or without the leading #. }
function TryHexToColor(const Hex: string; out Color: Integer): Boolean;

implementation

uses
  SysUtils, Math;

function ChannelLuminance(Channel: Integer): Double;
var
  Value: Double;
begin
  Value := Channel / 255;
  if Value <= 0.04045 then
    Result := Value / 12.92
  else
    Result := Power((Value + 0.055) / 1.055, 2.4);
end;

function RelativeLuminance(Color: Integer): Double;
begin
  Result := 0.2126 * ChannelLuminance(Color and $FF) +
    0.7152 * ChannelLuminance((Color shr 8) and $FF) +
    0.0722 * ChannelLuminance((Color shr 16) and $FF);
end;

function ContrastRatio(First, Second: Integer): Double;
var
  FirstLuminance, SecondLuminance: Double;
begin
  FirstLuminance := RelativeLuminance(First);
  SecondLuminance := RelativeLuminance(Second);
  Result := (Max(FirstLuminance, SecondLuminance) + 0.05) /
    (Min(FirstLuminance, SecondLuminance) + 0.05);
end;

function ReadableTextColor(Background: Integer): Integer;
begin
  if ContrastRatio(ccWhite, Background) > ContrastRatio(ccBlack, Background) then
    Result := ccWhite
  else
    Result := ccBlack;
end;

function PassesAA(Text, Background: Integer; LargeText: Boolean): Boolean;
begin
  if LargeText then
    Result := ContrastRatio(Text, Background) >= ccLargeText
  else
    Result := ContrastRatio(Text, Background) >= ccNormalText;
end;

function TryHexToColor(const Hex: string; out Color: Integer): Boolean;
var
  Digits: string;
  Index, Value: Integer;
begin
  Color := 0;
  Result := False;
  Digits := Trim(Hex);
  if (Digits <> '') and (Digits[1] = '#') then
    Delete(Digits, 1, 1);
  if Length(Digits) = 3 then
    Digits := Digits[1] + Digits[1] + Digits[2] + Digits[2] + Digits[3] + Digits[3];
  if Length(Digits) <> 6 then
    Exit;
  for Index := 1 to 6 do
    if Pos(UpCase(Digits[Index]), '0123456789ABCDEF') = 0 then
      Exit;
  Value := StrToInt('$' + Digits);
  Color := ((Value and $FF) shl 16) or (Value and $FF00) or ((Value shr 16) and $FF);
  Result := True;
end;

end.
