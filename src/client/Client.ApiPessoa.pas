unit Client.ApiPessoa;

interface

uses
  System.Generics.Collections,
  DTO.Pessoa;

type
  TResumoIntegracao = record
    Processados: Integer;
    Sucesso: Integer;
    Falha: Integer;
  end;

  TResumoLote = record
    Inseridos: Integer;
    Duplicados: Integer;
  end;

  IPessoaApiClient = interface
    ['{5B7A2C10-0400-4E21-9E10-100000000400}']
    function Listar: TObjectList<TPessoaDTO>;
    function ObterPorId(const AId: Int64): TPessoaDTO;
    function Inserir(const ADto: TPessoaDTO): Int64;
    procedure Atualizar(const AId: Int64; const ADto: TPessoaDTO);
    procedure Excluir(const AId: Int64);
    function InserirLote(const ADtos: TObjectList<TPessoaDTO>): TResumoLote;
    function AtualizarCeps: TResumoIntegracao;
  end;

  TPessoaApiClient = class(TInterfacedObject, IPessoaApiClient)
  private
    FBaseUrl: string;
    FConnectTimeoutMs: Integer;
    FReadTimeoutMs: Integer;
    function HttpGet(const ARota: string): string;
    function HttpPost(const ARota, ABody: string): string;
    function HttpPut(const ARota, ABody: string): string;
    procedure HttpDelete(const ARota: string);
  public

    // Connect curto: servidor fora do ar falha rápido. Read longo: o lote de 50k demora.
    constructor Create(const ABaseUrl: string = 'http://localhost:9000';
      const AConnectTimeoutMs: Integer = 5000;
      const AReadTimeoutMs: Integer = 600000);
    function Listar: TObjectList<TPessoaDTO>;
    function ObterPorId(const AId: Int64): TPessoaDTO;
    function Inserir(const ADto: TPessoaDTO): Int64;
    procedure Atualizar(const AId: Int64; const ADto: TPessoaDTO);
    procedure Excluir(const AId: Int64);
    function InserirLote(const ADtos: TObjectList<TPessoaDTO>): TResumoLote;
    function AtualizarCeps: TResumoIntegracao;
  end;

implementation

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  IdHTTP,
  Util.Json,
  DTO.Pessoa.Json;

function ExtrairMensagemErro(const ACorpo: string): string;
var
  Valor: TJSONValue;
  Mensagem: string;
begin
  Result := ACorpo;
  Valor := TJSONObject.ParseJSONValue(ACorpo);
  try
    if Valor is TJSONObject then
    begin
      Mensagem := TJsonUtil.LerString(TJSONObject(Valor), 'erro');
      if Mensagem <> '' then
        Result := Mensagem;
    end;
  finally
    Valor.Free;
  end;
end;

constructor TPessoaApiClient.Create(const ABaseUrl: string;
  const AConnectTimeoutMs, AReadTimeoutMs: Integer);
begin
  inherited Create;
  FBaseUrl := ABaseUrl;
  FConnectTimeoutMs := AConnectTimeoutMs;
  FReadTimeoutMs := AReadTimeoutMs;
end;

function TPessoaApiClient.HttpGet(const ARota: string): string;
var
  Http: TIdHTTP;
begin
  Http := TIdHTTP.Create(nil);
  try
    Http.ConnectTimeout := FConnectTimeoutMs;
    Http.ReadTimeout := FReadTimeoutMs;
    try
      Result := Http.Get(FBaseUrl + ARota);
    except
      on E: EIdHTTPProtocolException do
        raise Exception.Create(ExtrairMensagemErro(E.ErrorMessage));
    end;
  finally
    Http.Free;
  end;
end;

function TPessoaApiClient.HttpPost(const ARota, ABody: string): string;
var
  Http: TIdHTTP;
  Corpo: TStringStream;
begin
  Http := TIdHTTP.Create(nil);
  Corpo := TStringStream.Create(ABody, TEncoding.UTF8);
  try
    Http.ConnectTimeout := FConnectTimeoutMs;
    Http.ReadTimeout := FReadTimeoutMs;
    Http.Request.ContentType := 'application/json';
    Http.Request.Charset := 'utf-8';
    try
      Result := Http.Post(FBaseUrl + ARota, Corpo);
    except
      on E: EIdHTTPProtocolException do
        raise Exception.Create(ExtrairMensagemErro(E.ErrorMessage));
    end;
  finally
    Corpo.Free;
    Http.Free;
  end;
end;

function TPessoaApiClient.HttpPut(const ARota, ABody: string): string;
var
  Http: TIdHTTP;
  Corpo: TStringStream;
begin
  Http := TIdHTTP.Create(nil);
  Corpo := TStringStream.Create(ABody, TEncoding.UTF8);
  try
    Http.ConnectTimeout := FConnectTimeoutMs;
    Http.ReadTimeout := FReadTimeoutMs;
    Http.Request.ContentType := 'application/json';
    Http.Request.Charset := 'utf-8';
    try
      Result := Http.Put(FBaseUrl + ARota, Corpo);
    except
      on E: EIdHTTPProtocolException do
        raise Exception.Create(ExtrairMensagemErro(E.ErrorMessage));
    end;
  finally
    Corpo.Free;
    Http.Free;
  end;
end;

procedure TPessoaApiClient.HttpDelete(const ARota: string);
var
  Http: TIdHTTP;
begin
  Http := TIdHTTP.Create(nil);
  try
    Http.ConnectTimeout := FConnectTimeoutMs;
    Http.ReadTimeout := FReadTimeoutMs;
    try
      Http.Delete(FBaseUrl + ARota);
    except
      on E: EIdHTTPProtocolException do
        raise Exception.Create(ExtrairMensagemErro(E.ErrorMessage));
    end;
  finally
    Http.Free;
  end;
end;

function TPessoaApiClient.Listar: TObjectList<TPessoaDTO>;
begin
  Result := TPessoaJson.ListaFromJsonString(HttpGet('/pessoas'));
end;

function TPessoaApiClient.ObterPorId(const AId: Int64): TPessoaDTO;
begin
  Result := TPessoaJson.PessoaFromJsonString(HttpGet('/pessoas/' + IntToStr(AId)));
end;

function TPessoaApiClient.Inserir(const ADto: TPessoaDTO): Int64;
var
  Resposta: string;
  Valor: TJSONValue;
begin
  Resposta := HttpPost('/pessoas', TPessoaJson.PessoaToJsonString(ADto));
  Result := 0;
  Valor := TJSONObject.ParseJSONValue(Resposta);
  try
    if Valor is TJSONObject then
      Result := TJsonUtil.LerInt64(TJSONObject(Valor), 'idPessoa');
  finally
    Valor.Free;
  end;
end;

procedure TPessoaApiClient.Atualizar(const AId: Int64; const ADto: TPessoaDTO);
begin
  HttpPut('/pessoas/' + IntToStr(AId), TPessoaJson.PessoaToJsonString(ADto));
end;

procedure TPessoaApiClient.Excluir(const AId: Int64);
begin
  HttpDelete('/pessoas/' + IntToStr(AId));
end;

function TPessoaApiClient.InserirLote(const ADtos: TObjectList<TPessoaDTO>): TResumoLote;
var
  Resposta: string;
  Valor: TJSONValue;
  Obj: TJSONObject;
begin
  Result.Inseridos := 0;
  Result.Duplicados := 0;
  Resposta := HttpPost('/pessoas/lote', TPessoaJson.ListaToJsonString(ADtos));
  Valor := TJSONObject.ParseJSONValue(Resposta);
  try
    if Valor is TJSONObject then
    begin
      Obj := TJSONObject(Valor);
      Result.Inseridos := TJsonUtil.LerInt(Obj, 'inseridos');
      Result.Duplicados := TJsonUtil.LerInt(Obj, 'duplicados');
    end;
  finally
    Valor.Free;
  end;
end;

function TPessoaApiClient.AtualizarCeps: TResumoIntegracao;
var
  Resposta: string;
  Valor: TJSONValue;
  Obj: TJSONObject;
begin
  Result.Processados := 0;
  Result.Sucesso := 0;
  Result.Falha := 0;
  Resposta := HttpPost('/integracao/cep', '');
  Valor := TJSONObject.ParseJSONValue(Resposta);
  try
    if Valor is TJSONObject then
    begin
      Obj := TJSONObject(Valor);
      Result.Processados := TJsonUtil.LerInt(Obj, 'processados');
      Result.Sucesso := TJsonUtil.LerInt(Obj, 'sucesso');
      Result.Falha := TJsonUtil.LerInt(Obj, 'falha');
    end;
  finally
    Valor.Free;
  end;
end;

end.
