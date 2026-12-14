program PRNGVisualizer;

uses
  System.StartUpCopy,
  System.SysUtils,
  FMX.Forms,
  Visualization.Main in 'Visualization.Main.pas',
  Visualization.Model in 'Visualization.Model.pas';

begin
  Application.Initialize;
  Application.CreateForm(TVisualizationForm, VisualizationForm);
  if (ParamCount=2) and SameText(ParamStr(1),'--smoke-test') then
  begin
    try
      // CreateForm is deferred until Run in FMX; tests do not enter Run.
      Application.RealCreateForms;
      VisualizationForm.RunSmokeTests(ParamStr(2));
    except
      ExitCode := 1;
    end;
  end
  else
    Application.Run;
end.
