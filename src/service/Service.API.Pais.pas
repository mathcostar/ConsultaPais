unit Service.API.Pais;

interface

uses
  System.SysUtils,
  System.JSON,
  System.Net.HttpClient,
  System.Net.URLClient,
  System.NetEncoding,
  System.Net.HttpClientComponent,
  System.Generics.Collections,
  Model.Pais;

type
  EServicePais = class(Exception);

  EServicePaisTempoExcedido = class(EServicePais);
  EServicePaisNaoEncontrado = class(EServicePais);
  EServicePaisRetornoInvalido = class(EServicePais);

  TServicePais = class
  private
    FHttpClient: TNetHTTPClient;
  public
    constructor Create;
    destructor Destroy; override;

    function ObterPorNome(const pNome: string; const pSimularTimeOut: Boolean): TPais;
    function ObterResposta(const pSimularTimeOut: Boolean; const pNomePais: string): IHTTPResponse;
  end;

implementation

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
var
  lResposta: IHTTPResponse;
  lJSONArray: TJSONArray;
  lObjeto: TJSONObject;
  lMoeda: TJSONObject;
  lJSONPair: TJSONPair;
  lCapitalArray: TJSONArray;
begin
  Result := Default(TPais);

  try
    lResposta := ObterResposta(pSimularTimeOut, pNome);

    if lResposta.StatusCode <> HTTP_OK then
      raise EServicePaisRetornoInvalido.CreateFmt('%d - %s',
        [lResposta.StatusCode, lResposta.StatusText]);

    lJSONArray := TJSONObject.ParseJSONValue(lResposta.ContentAsString(TEncoding.UTF8)) as TJSONArray;
    try
      if not Assigned(lJSONArray) or (lJSONArray.Count = 0) then
        raise EServicePaisNaoEncontrado.Create('País não encontrado');

      lObjeto := lJSONArray.Items[0] as TJSONObject;

      Result.Nome := lObjeto.GetValue<string>('name.official');

      if lObjeto.TryGetValue<TJSONArray>('capital', lCapitalArray) and (lCapitalArray.Count > 0) then
        Result.Capital := lCapitalArray.Items[0].Value;

      Result.Regiao := lObjeto.GetValue<string>('region');
      Result.Populacao := lObjeto.GetValue<Integer>('population');

      lMoeda := lObjeto.GetValue<TJSONObject>('currencies');

      lJSONPair := lMoeda.Pairs[0];

      Result.AbreviacaoMoeda := lJSONPair.JsonString.Value;
      Result.NomeMoeda := lJSONPair.JsonValue.GetValue<string>('name');
      Result.SimboloMoeda := lJSONPair.JsonValue.GetValue<string>('symbol');

    finally
      lJSONArray.Free();
    end;
  except
    on E: ENetHTTPClientException do
      raise EServicePaisTempoExcedido.Create('Tempo de resposta excedido, por favor tente novamente.');

    on E: EServicePais do
      raise;
  end;
end;

function TServicePais.ObterResposta(const pSimularTimeOut: Boolean; const pNomePais: string): IHTTPResponse;
const
  URL_PADRAO = 'https://restcountries.com/v3.1/name/';
  URL_TIMEOUT = 'http://10.255.255.1';
begin
  if pSimularTimeOut then
    Exit(FHttpClient.Get(URL_TIMEOUT));

  Result := FHttpClient.Get(URL_PADRAO + TNetEncoding.URL.Encode(pNomePais));
end;


end.
