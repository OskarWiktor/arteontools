{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit colorcontrast_lazarus;

{$warn 5023 off : no warning about unused units}
interface

uses
  ColorContrast, ContrastLabel, LazarusPackageIntf;

implementation

procedure Register;
begin
  RegisterUnit('ContrastLabel', @ContrastLabel.Register);
end;

initialization
  RegisterPackage('colorcontrast_lazarus', @Register);
end.
