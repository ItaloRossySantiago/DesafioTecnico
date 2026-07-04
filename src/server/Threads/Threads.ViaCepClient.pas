unit Threads.ViaCepClient;

interface

type
  TViaCepResultado = record
    Encontrado: Boolean;
    Uf: string;
    Cidade: string;
    Bairro: string;
    Logradouro: string;
    Complemento: string;
  end;

  IViaCepClient = interface
    ['{5B7A2C10-0200-4E21-9E10-100000000200}']
    function Consultar(const ACepSomenteDigitos: string): TViaCepResultado;
  end;

  // THTTPClient (WinHTTP): o SO resolve o nome e tenta IPv6 e IPv4 até conectar,
  // como o navegador. TIdHTTP não serve aqui: recalcula o IPVersion pelo host da
  // URL e força IPv4, que no ViaCEP desta rede não responde — trava até o timeout.
  TViaCepClient = class(TInterfacedObject, IViaCepClient)
  private
    FBaseUrl: string;
    FConnectTimeoutMs: Integer;
    FReadTimeoutMs: Integer;
  public
    constructor Create(const ABaseUrl: string = 'http://viacep.com.br/ws/';
      const AConnectTimeoutMs: Integer = 4000;
      const AReadTimeoutMs: Integer = 8000);
    function Consultar(const ACepSomenteDigitos: string): TViaCepResultado;
  end;

implementation

uses
  System.SysUtils,
  System.JSON,
  System.Net.HttpClient,
  Util.Json;

constructor TViaCepClient.Create(const ABaseUrl: string;
  const AConnectTimeoutMs, AReadTimeoutMs: Integer);
begin
  inherited Create;
  FBaseUrl := ABaseUrl;
  FConnectTimeoutMs := AConnectTimeoutMs;
  FReadTimeoutMs := AReadTimeoutMs;
end;

function TViaCepClient.Consultar(const ACepSomenteDigitos: string): TViaCepResultado;
var
  Http: THTTPClient;
  Resposta: IHTTPResponse;
  Corpo: string;
  Valor, ErroVal: TJSONValue;
  Obj: TJSONObject;
begin
  Result.Encontrado := False;

  // Instância por chamada: THTTPClient não é thread-safe entre requisições concorrentes.
  Http := THTTPClient.Create;
  try
    Http.ConnectionTimeout := FConnectTimeoutMs;
    Http.ResponseTimeout := FReadTimeoutMs;
    Http.HandleRedirects := True;
    Resposta := Http.Get(FBaseUrl + ACepSomenteDigitos + '/json/');

    // THTTPClient não lança exceção em status de erro; o worker precisa da causa.
    if Resposta.StatusCode <> 200 then
      raise Exception.CreateFmt('ViaCEP respondeu HTTP %d', [Resposta.StatusCode]);
    Corpo := Resposta.ContentAsString(TEncoding.UTF8);
  finally
    Http.Free;
  end;

  Valor := TJSONObject.ParseJSONValue(Corpo);
  try
    if not (Valor is TJSONObject) then
      Exit;
    Obj := TJSONObject(Valor);

    // CEP bem formado porém inexistente: a API responde 200 com {"erro": true}.
    ErroVal := Obj.GetValue('erro');
    if (ErroVal <> nil) and SameText(ErroVal.Value, 'true') then
      Exit;

    Result.Encontrado := True;
    Result.Uf := TJsonUtil.LerString(Obj, 'uf');
    Result.Cidade := TJsonUtil.LerString(Obj, 'localidade'); // nome do campo na API
    Result.Bairro := TJsonUtil.LerString(Obj, 'bairro');
    Result.Logradouro := TJsonUtil.LerString(Obj, 'logradouro');
    Result.Complemento := TJsonUtil.LerString(Obj, 'complemento');
  finally
    Valor.Free;
  end;
end;

end.
