{ A label that keeps its text readable on any background.
  https://arteontools.com/colours/palettes-contrast/color-contrast-checker
  MIT License, see LICENSE. }
unit ContrastLabel;

{$mode objfpc}{$H+}

interface

uses
  Classes, Graphics, Controls, StdCtrls;

type
  { TContrastLabel draws its caption in black or white, whichever has the
    higher contrast with the color behind it. The color comes from the label
    itself, or from its parent when the label is transparent. A disabled label
    keeps the standard gray look. }
  TContrastLabel = class(TLabel)
  protected
    procedure DoDrawText(var Rect: TRect; Flags: Longint); override;
  public
    { The color behind the caption, resolved to plain RGB. }
    function BackgroundColor: TColor;
    { The color the caption is drawn with. }
    function TextColor: TColor;
    { Contrast between the caption and the background, from 1 to 21. }
    function Contrast: Double;
  end;

procedure Register;

implementation

uses
  LResources, ColorContrast;

procedure TContrastLabel.DoDrawText(var Rect: TRect; Flags: Longint);
begin
  if IsEnabled then
    Canvas.Font.Color := TextColor;
  inherited DoDrawText(Rect, Flags);
end;

function TContrastLabel.BackgroundColor: TColor;
begin
  if Transparent and Assigned(Parent) then
    Result := Parent.GetRGBColorResolvingParent
  else
    Result := GetRGBColorResolvingParent;
end;

function TContrastLabel.TextColor: TColor;
begin
  Result := ReadableTextColor(BackgroundColor);
end;

function TContrastLabel.Contrast: Double;
begin
  Result := ContrastRatio(TextColor, BackgroundColor);
end;

procedure Register;
begin
  {$I contrastlabel_icon.lrs}
  RegisterComponents('Misc', [TContrastLabel]);
end;

end.
