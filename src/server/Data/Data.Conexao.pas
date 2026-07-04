unit Data.Conexao;

interface

uses
  FireDAC.Comp.Client;

type
  TConfigBanco = record
    Host: string;
    Porta: Integer;
    Database: string;
    Usuario: string;
    Senha: string;
    LibPQ: string;
  end;

  IConexaoFactory = interface
    ['{5B7A2C10-0003-4E21-9E10-100000000003}']
    function CriarConexao: TFDConnection;
  end;

  TConexaoFactory = class(TInterfacedObject, IConexaoFactory)
  private
    FConfig: TConfigBanco;
  public
    constructor Create(const AConfig: TConfigBanco);
    function CriarConexao: TFDConnection;
    class function CarregarConfig(const AIniPath: string): TConfigBanco; static;

    class procedure ConfigurarLibPQ(const ACaminho: string); static;
  end;

implementation

uses
  Winapi.Windows,
  System.SysUtils,
  System.IniFiles,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.Stan.Def,
  FireDAC.Stan.Async, FireDAC.Phys, FireDAC.Phys.Intf,
  FireDAC.Phys.PG, FireDAC.Phys.PGDef, FireDAC.DApt;

var
  GDriverLinkPG: TFDPhysPgDriverLink = nil;

constructor TConexaoFactory.Create(const AConfig: TConfigBanco);
begin
  inherited Create;
  FConfig := AConfig;
end;

function TConexaoFactory.CriarConexao: TFDConnection;
var
  Conn: TFDConnection;
begin
  Conn := TFDConnection.Create(nil);
  try
    Conn.LoginPrompt := False;
    Conn.Params.Clear;
    Conn.Params.Add('DriverID=PG');
    Conn.Params.Add('Server=' + FConfig.Host);
    Conn.Params.Add('Port=' + IntToStr(FConfig.Porta));
    Conn.Params.Add('Database=' + FConfig.Database);
    Conn.Params.Add('User_Name=' + FConfig.Usuario);
    Conn.Params.Add('Password=' + FConfig.Senha);

    // UTF-8: os retornos do ViaCEP têm acentuação.
    Conn.Params.Add('CharacterSet=UTF8');
    Result := Conn;
  except
    Conn.Free;
    raise;
  end;
end;

class function TConexaoFactory.CarregarConfig(const AIniPath: string): TConfigBanco;
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(AIniPath);
  try
    Result.Host := Ini.ReadString('Banco', 'Host', 'localhost');
    Result.Porta := Ini.ReadInteger('Banco', 'Porta', 5432);
    Result.Database := Ini.ReadString('Banco', 'Database', 'desafio_tecnico');
    Result.Usuario := Ini.ReadString('Banco', 'Usuario', 'postgres');
    Result.Senha := Ini.ReadString('Banco', 'Senha', 'postgres');

    // A bitness da libpq precisa casar com a do executável.
    {$IFDEF WIN64}
    Result.LibPQ := Ini.ReadString('Banco', 'LibPQ64', '');
    {$ELSE}
    Result.LibPQ := Ini.ReadString('Banco', 'LibPQ32', '');
    {$ENDIF}
    if Result.LibPQ = '' then
      Result.LibPQ := Ini.ReadString('Banco', 'LibPQ', '');
  finally
    Ini.Free;
  end;
end;

class procedure TConexaoFactory.ConfigurarLibPQ(const ACaminho: string);
begin
  if ACaminho = '' then
    Exit;

  // As dependências da libpq moram na mesma pasta; inclui a pasta na busca de DLLs do processo.
  SetDllDirectory(PChar(ExtractFilePath(ACaminho)));
  if GDriverLinkPG = nil then
    GDriverLinkPG := TFDPhysPgDriverLink.Create(nil);
  GDriverLinkPG.VendorLib := ACaminho;
end;

initialization

finalization
  GDriverLinkPG.Free;

end.
