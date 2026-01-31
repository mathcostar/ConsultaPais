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
  private
    procedure PreencherCampos(pPais: TPais);
    procedure ConsultarPais(const pTimeOut: Boolean);
    procedure ControlarEstadoConsulta(const pEmExecucao: Boolean);
    procedure LimparCampos;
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
  lNomePais := edtConsultarPais.Text;

  ControlarEstadoConsulta (True);

  TTask.Run(
    procedure
    var
      lConsultaPais: TServicePais;
      lPais: TPais;
      lMensagemErro: string;
    begin
      lMensagemErro := '';

      lConsultaPais := TServicePais.Create;
      try
        try
          lPais := lConsultaPais.ObterPorNome(lNomePais, pTimeOut);

          TThread.Queue(nil,
            procedure
              begin
                PreencherCampos(lPais);
              end
          );

        except
          on E: EServicePaisTempoExcedido do
            lMensagemErro := E.Message;

          on E: EServicePaisNaoEncontrado do
            lMensagemErro := E.Message;

          on E: EServicePaisRetornoInvalido do
            lMensagemErro := 'Erro na API: ' + sLineBreak + E.Message;

          on E: Exception do
            lMensagemErro := 'Erro inesperado: ' + sLineBreak + E.Message;
        end;

        if lMensagemErro <> '' then
          TThread.Queue(nil,
            procedure
              begin
                ShowMessage(lMensagemErro);
              end
          );

      finally
        lConsultaPais.Free;

        TThread.Queue(nil,
          procedure
            begin
              ControlarEstadoConsulta(False);
            end
        );
      end;
    end
  );
end;

procedure TfrmPrincipal.edtConsultarPaisChange(Sender: TObject);
begin
  btnConsultar.Enabled := edtConsultarPais.Text <> '';
end;

procedure TfrmPrincipal.PreencherCampos(pPais: TPais);
begin
  LimparCampos();

  edtResultadoNome.Text := pPais.Nome;
  edtResultadoCapital.Text := pPais.Capital;
  edtResultadoRegiao.Text := pPais.Regiao;
  edtResultadoPopulacao.Text := IntToStr(pPais.Populacao);
  edtResultadoMoeda.Text := pPais.NomeMoeda + ' | ' + pPais.AbreviacaoMoeda + ' | ' + pPais.SimboloMoeda;
end;

procedure TfrmPrincipal.ControlarEstadoConsulta(const pEmExecucao: Boolean);
begin
  edtConsultarPais.Enabled := not pEmExecucao;
  lblBuscando.Visible := pEmExecucao;
  btnConsultar.Enabled := (not pEmExecucao) and (edtConsultarPais.Text <> '');
  btnTimeOut.Enabled := not pEmExecucao;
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
