program TestColorContrast;

{$IFDEF FPC}{$MODE DELPHI}{$ENDIF}
{$APPTYPE CONSOLE}

uses
  SysUtils,
  ColorContrast in 'ColorContrast.pas';

var
  Failures: Integer = 0;

procedure Check(const Name: string; Passed: Boolean);
begin
  if Passed then
    Exit;
  Inc(Failures);
  WriteLn('FAILED: ', Name);
end;

procedure CheckRatio(const First, Second: string; Expected: Double);
var
  FirstColor, SecondColor: Integer;
begin
  Check(First + ' parses', TryHexToColor(First, FirstColor));
  Check(Second + ' parses', TryHexToColor(Second, SecondColor));
  Check(First + ' on ' + Second,
    Abs(ContrastRatio(FirstColor, SecondColor) - Expected) < 0.005);
end;

var
  Color: Integer;
begin
  CheckRatio('#000000', '#FFFFFF', 21);
  CheckRatio('#FFFFFF', '#000000', 21);
  CheckRatio('#1A73E8', '#1A73E8', 1);
  CheckRatio('#767676', '#FFFFFF', 4.54);
  CheckRatio('#777777', '#FFFFFF', 4.48);
  CheckRatio('#0000FF', '#FFFFFF', 8.59);
  CheckRatio('#FF0000', '#FFFFFF', 4.00);

  Check('red is stored as $0000FF', TryHexToColor('#F00', Color) and (Color = $0000FF));
  Check('no leading hash', TryHexToColor('00ff00', Color) and (Color = $00FF00));
  Check('spaces around', TryHexToColor('  #abc ', Color) and (Color = $CCBBAA));
  Check('empty', not TryHexToColor('', Color));
  Check('only a hash', not TryHexToColor('#', Color));
  Check('wrong length', not TryHexToColor('#12345', Color));
  Check('wrong digit', not TryHexToColor('#12345G', Color));
  Check('sign is not a digit', not TryHexToColor('#-12345', Color));
  Check('a word', not TryHexToColor('purple', Color));

  Check('white text on blue', ReadableTextColor($FF0000) = ccWhite);
  Check('black text on yellow', ReadableTextColor($00FFFF) = ccBlack);
  Check('#777777 fails as normal text', not PassesAA($777777, ccWhite));
  Check('#777777 passes as large text', PassesAA($777777, ccWhite, True));

  if Failures > 0 then
    Halt(1);
  WriteLn('All tests passed.');
end.
