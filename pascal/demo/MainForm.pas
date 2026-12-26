unit MainForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ContrastLabel;

type
  TContrastForm = class(TForm)
  private
    FSample: TPanel;
    FSampleLabel: TContrastLabel;
    FColorButton: TColorButton;
    FResult: TLabel;
    procedure ColorChanged(Sender: TObject);
    procedure ShowResult;
  public
    constructor Create(TheOwner: TComponent); override;
  end;

var
  ContrastForm: TContrastForm;

implementation

constructor TContrastForm.Create(TheOwner: TComponent);
begin
  inherited CreateNew(TheOwner);
  Caption := 'TContrastLabel demo';
  SetBounds(200, 200, 460, 260);
  Position := poScreenCenter;

  FSample := TPanel.Create(Self);
  FSample.Parent := Self;
  FSample.Align := alTop;
  FSample.Height := 140;
  FSample.BevelOuter := bvNone;
  FSample.Color := RGBToColor(26, 115, 232);

  FSampleLabel := TContrastLabel.Create(Self);
  FSampleLabel.Parent := FSample;
  FSampleLabel.Align := alClient;
  FSampleLabel.Alignment := taCenter;
  FSampleLabel.Layout := tlCenter;
  FSampleLabel.Font.Size := 20;
  FSampleLabel.Caption := 'Readable on any color';

  FColorButton := TColorButton.Create(Self);
  FColorButton.Parent := Self;
  FColorButton.SetBounds(16, 160, 200, 36);
  FColorButton.Caption := 'Choose the background';
  FColorButton.ButtonColor := FSample.Color;
  FColorButton.OnColorChanged := @ColorChanged;

  FResult := TLabel.Create(Self);
  FResult.Parent := Self;
  FResult.SetBounds(16, 212, 420, 24);
  ShowResult;
end;

procedure TContrastForm.ColorChanged(Sender: TObject);
begin
  FSample.Color := FColorButton.ButtonColor;
  ShowResult;
end;

procedure TContrastForm.ShowResult;
begin
  FResult.Caption := Format('Contrast %.2f to 1', [FSampleLabel.Contrast]);
end;

end.
