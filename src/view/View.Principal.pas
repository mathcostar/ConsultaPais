unit View.Principal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Model.Pais;

type
  TfrmPrincipal = class(TForm)
    edtConsultarPais: TEdit;
    edtResultadoNome: TEdit;
    edtResultadoCapital: TEdit;
    edtResultadoRegiao: TEdit;
    edtResultadoPopulacao: TEdit;
    edtResultadoMoeda: TEdit;
    pnlResultado: TPanel;
    pnlConsulta: TPanel;
    btnConsultar: TButton;
    lblResultadoNome: TLabel;
    lblResultadoCapital: TLabel;
    lblResultadoRegiao: TLabel;
    lblResultadoPopulacao: TLabel;
    lblResultadoMoeda: TLabel;
    lblTitulo: TLabel;
    btnTimeOut: TButton;
    lblBuscando: TLabel;
    procedure edtConsultarPaisChange(Sender: TObject);
    procedure btnConsultarClick(Sender: TObject);
    procedure btnTimeOutClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    FFormAtivo: Boolean;

    procedure PreencherCampos(pPais: TPais);
    procedure ConsultarPais(const pTimeOut: Boolean);
    procedure ControlarEstadoConsulta(const pConsultaEmExecucao: Boolean);
    procedure LimparCampos;

    function NomePaisValido: Boolean;
  end;

var
  frmPrincipal: TfrmPrincipal;

implementation

uses
  System.Threading,
  Service.API.Pais;

{$R *.dfm}

procedure TfrmPrincipal.btnConsultarClick(Sender: TObject);
begin
  ConsultarPais(False);
end;

procedure TfrmPrincipal.btnTimeOutClick(Sender: TObject);
begin
  ConsultarPais(True);
end;

procedure TfrmPrincipal.ConsultarPais(const pTimeOut: Boolean);
var
  lNomePais: string;
begin
  if (not pTimeOut) and (not NomePaisValido()) then
    begin
      ShowMessage('Informe um nome válido.');
      edtConsultarPais.Clear();
      edtConsultarPais.SetFocus();
      Exit();
    end;

  LimparCampos();

  lNomePais := edtConsultarPais.Text;

  ControlarEstadoConsulta(True);

  TTask.Run(
  procedure
  var
    lConsultaPais: IServicePais;
    lPais: TPais;
    lMensagemErro: string;
  begin
    lMensagemErro := '';

    lConsultaPais := TServicePais.Create;
    try
      lPais := lConsultaPais.ObterPorNome(lNomePais, pTimeOut);

      TThread.Queue(nil,
        procedure
          begin
            if not FFormAtivo then
              Exit();

            PreencherCampos(lPais);

            ControlarEstadoConsulta(False);
          end
      );

    except
      on E: Exception do
        lMensagemErro := E.Message;
    end;

    if (lMensagemErro <> '') then
      TThread.Queue(nil,
        procedure
          begin
            if not FFormAtivo then
              Exit();

            ShowMessage(lMensagemErro);

            ControlarEstadoConsulta(False);
          end
      );
  end
  );
end;


procedure TfrmPrincipal.edtConsultarPaisChange(Sender: TObject);
begin
  btnConsultar.Enabled := edtConsultarPais.Text <> '';
end;

procedure TfrmPrincipal.FormCreate(Sender: TObject);
begin
  FFormAtivo := True;
end;

procedure TfrmPrincipal.FormDestroy(Sender: TObject);
begin
  FFormAtivo := False;
end;

procedure TfrmPrincipal.PreencherCampos(pPais: TPais);
begin
  LimparCampos();

  edtResultadoNome.Text := pPais.Nome;
  edtResultadoCapital.Text := pPais.Capital;
  edtResultadoRegiao.Text := pPais.Regiao;
  edtResultadoPopulacao.Text := FormatFloat('#,##0', pPais.Populacao);
  edtResultadoMoeda.Text := pPais.NomeMoeda + ' | ' + pPais.AbreviacaoMoeda + ' | ' + pPais.SimboloMoeda;
end;

function TfrmPrincipal.NomePaisValido: Boolean;
begin
  Result := Trim(edtConsultarPais.Text) <> '';
end;

procedure TfrmPrincipal.ControlarEstadoConsulta(const pConsultaEmExecucao: Boolean);
begin
  edtConsultarPais.Enabled := not pConsultaEmExecucao;
  lblBuscando.Visible := pConsultaEmExecucao;
  btnConsultar.Enabled := (not pConsultaEmExecucao) and (edtConsultarPais.Text <> '');
  btnTimeOut.Enabled := not pConsultaEmExecucao;
end;

procedure TfrmPrincipal.LimparCampos;
begin
  edtResultadoNome.Clear();
  edtResultadoCapital.Clear();
  edtResultadoRegiao.Clear();
  edtResultadoPopulacao.Clear();
  edtResultadoMoeda.Clear();
end;

end.
