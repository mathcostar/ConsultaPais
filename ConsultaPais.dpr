program ConsultaPais;

uses
  Vcl.Forms,
  View.Principal in 'src\view\View.Principal.pas' {frmPrincipal},
  Service.API.Pais in 'src\service\Service.API.Pais.pas',
  Model.Pais in 'src\model\Model.Pais.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  Application.Run;
end.
