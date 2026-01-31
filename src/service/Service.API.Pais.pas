unit Service.API.Pais;

interface

uses
  System.SysUtils,
  System.JSON,
  System.Net.HttpClient,
  System.NetEncoding,
  System.Net.HttpClientComponent,
  System.Generics.Collections,
  Model.Pais;

type
  EServicePais = class(Exception);

  EServicePaisTempoExcedido = class(EServicePais)
  public
    constructor Create;
  end;

  EServicePaisNaoEncontrado = class(EServicePais)
  public
    constructor Create;
  end;

  EServicePaisRetornoInvalido = class(EServicePais)
  public
    constructor CreateComStatusCode(const pStatusCode: Integer; const pMensagemRetorno: string);
    constructor CreateComMensagem(const pMensagem: string);
    constructor CreateFormatoInvalido;
  end;

  IServicePais = interface
    ['{3A975FD1-37C6-48FF-B12B-446B855C36B4}']
    function ObterPorNome(const pNome: string; const pSimularTimeOut: Boolean): TPais;
  end;

  TServicePais = class(TInterfacedObject, IServicePais)
  private
    FHttpClient: TNetHTTPClient;

    function ExecutarRequisicao(const pSimularTimeOut: Boolean; const pNomePais: string): IHTTPResponse;
    function PaisPossuiMoeda(const pObjeto: TJSONObject; out pMoeda: TJSONObject): Boolean;
    function PaisPossuiCapital(const pObjeto: TJSONObject; out pCapital: TJSONArray): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    function ObterPorNome(const pNome: string; const pSimularTimeOut: Boolean): TPais;
  end;

implementation

{ EServicePaisTempoExcedido }

constructor EServicePaisTempoExcedido.Create;
begin
  inherited Create('Tempo de resposta excedido, por favor tente novamente.');
end;

{ EServicePaisNaoEncontrado }

constructor EServicePaisNaoEncontrado.Create;
begin
  inherited Create('País não encontrado');
end;

{ EServicePaisRetornoInvalido }

constructor EServicePaisRetornoInvalido.CreateComStatusCode(const pStatusCode: Integer; const pMensagemRetorno: string);
begin
  inherited CreateFmt('Erro HTTP %d:%s%s', [pStatusCode, sLineBreak, pMensagemRetorno]);
end;

constructor EServicePaisRetornoInvalido.CreateComMensagem(const pMensagem: string);
begin
  inherited Create(pMensagem);
end;

constructor EServicePaisRetornoInvalido.CreateFormatoInvalido;
begin
  inherited Create('Resposta da API em formato inválido');
end;

{ TServicePais }

constructor TServicePais.Create;
begin
  FHttpClient := TNetHTTPClient.Create(nil);
  FHttpClient.ConnectionTimeout := 5000;
  FHttpClient.ResponseTimeout := 5000;
end;

destructor TServicePais.Destroy;
begin
  FHttpClient.Free();

  inherited;
end;

function TServicePais.ObterPorNome(const pNome: string; const pSimularTimeOut: Boolean): TPais;
const
  HTTP_OK = 200;
  HTTP_NOT_FOUND = 404;

  MENSAGEM_PAIS_SEM_MOEDA = 'País sem moeda.';
  MENSAGEM_PAIS_SEM_CAPITAL = 'Capital não informado.';
var
  lResposta: IHTTPResponse;
  lJSONValue: TJSONValue;
  lJSONArray: TJSONArray;
  lObjeto: TJSONObject;
  lMoeda: TJSONObject;
  lJSONPair: TJSONPair;
  lCapitalArray: TJSONArray;
begin
  Result := Default(TPais);

  try
    lResposta := ExecutarRequisicao(pSimularTimeOut, pNome);

    if lResposta.StatusCode = HTTP_NOT_FOUND then
      raise EServicePaisNaoEncontrado.Create();

    if lResposta.StatusCode <> HTTP_OK then
      raise EServicePaisRetornoInvalido.CreateComStatusCode(lResposta.StatusCode, lResposta.StatusText);

    lJSONValue := TJSONObject.ParseJSONValue(lResposta.ContentAsString(TEncoding.UTF8));
    try
      if not (lJSONValue is TJSONArray) then
        raise EServicePaisRetornoInvalido.CreateFormatoInvalido();

      lJSONArray := lJSONValue as TJSONArray;

      if lJSONArray.Count = 0 then
        raise EServicePaisNaoEncontrado.Create();

      lObjeto := lJSONArray.Items[0] as TJSONObject;

      Result.Nome := lObjeto.GetValue<string>('name.official');
      Result.Regiao := lObjeto.GetValue<string>('region');
      Result.Populacao := lObjeto.GetValue<Integer>('population');

      if PaisPossuiCapital(lObjeto, lCapitalArray) then
        Result.Capital := lCapitalArray.Items[0].Value
      else
        Result.Capital := MENSAGEM_PAIS_SEM_CAPITAL;

      if PaisPossuiMoeda(lObjeto, lMoeda) then
        begin
          lJSONPair := lMoeda.Pairs[0];
          Result.AbreviacaoMoeda := lJSONPair.JsonString.Value;

          if not lJSONPair.JsonValue.TryGetValue<string>('name', Result.NomeMoeda) then
            Result.NomeMoeda := '';

          if not lJSONPair.JsonValue.TryGetValue<string>('symbol', Result.SimboloMoeda) then
            Result.SimboloMoeda := '';
        end
      else
        begin
          Result.NomeMoeda := MENSAGEM_PAIS_SEM_MOEDA;
          Result.AbreviacaoMoeda := '';
          Result.SimboloMoeda := '';
        end;

    finally
      lJSONValue.Free();
    end;

  except
    on E: ENetHTTPClientException do
      raise EServicePaisTempoExcedido.Create();

    on E: EServicePais do
      raise;

    on E: EJSONException do
      raise EServicePaisRetornoInvalido.CreateComMensagem('Erro ao processar resposta: ' + E.Message);

    on E: Exception do
      raise EServicePaisRetornoInvalido.CreateComMensagem('Erro inesperado: ' + E.Message);
  end;
end;

function TServicePais.ExecutarRequisicao(const pSimularTimeOut: Boolean; const pNomePais: string): IHTTPResponse;
const
  URL_API = 'https://restcountries.com/v3.1/name/';
  URL_TIMEOUT_TEST = 'http://10.255.255.1';
begin
  if pSimularTimeOut then
    Exit(FHttpClient.Get(URL_TIMEOUT_TEST));

  Result := FHttpClient.Get(URL_API + TNetEncoding.URL.Encode(pNomePais));
end;

function TServicePais.PaisPossuiMoeda(const pObjeto: TJSONObject; out pMoeda: TJSONObject): Boolean;
begin
  Result := pObjeto.TryGetValue<TJSONObject>('currencies', pMoeda) and
    Assigned(pMoeda) and (pMoeda.Count > 0);
end;

function TServicePais.PaisPossuiCapital(const pObjeto: TJSONObject; out pCapital: TJSONArray): Boolean;
begin
  Result := pObjeto.TryGetValue<TJSONArray>('capital', pCapital) and
    Assigned(pCapital) and (pCapital.Count > 0);
end;

end.
