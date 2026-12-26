program contrastdemo;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Interfaces, Forms, MainForm;

begin
  RequireDerivedFormResource := False;
  Application.Initialize;
  Application.CreateForm(TContrastForm, ContrastForm);
  Application.Run;
end.
