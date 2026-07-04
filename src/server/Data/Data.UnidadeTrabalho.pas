unit Data.UnidadeTrabalho;

interface

uses
  FireDAC.Comp.Client,
  Data.Contratos,
  Data.Conexao;

type

  TUnidadeTrabalho = class(TInterfacedObject, IUnidadeTrabalho)
  private
    FConexao: TFDConnection;
    FPessoas: IPessoaRepositorio;
    FIntegracoes: IIntegracaoRepositorio;
  public
    constructor Create(const AConexaoFactory: IConexaoFactory);
    destructor Destroy; override;
    function Pessoas: IPessoaRepositorio;
    function Integracoes: IIntegracaoRepositorio;
    procedure IniciarTransacao;
    procedure Confirmar;
    procedure Desfazer;
  end;

  TUnidadeTrabalhoFactory = class(TInterfacedObject, IUnidadeTrabalhoFactory)
  private
    FConexaoFactory: IConexaoFactory;
  public
    constructor Create(const AConexaoFactory: IConexaoFactory);
    function Criar: IUnidadeTrabalho;
  end;

implementation

uses
  Data.PessoaRepositorio,
  Data.IntegracaoRepositorio;

constructor TUnidadeTrabalho.Create(const AConexaoFactory: IConexaoFactory);
begin
  inherited Create;
  FConexao := AConexaoFactory.CriarConexao;
end;

destructor TUnidadeTrabalho.Destroy;
begin

  // Transação esquecida em aberto é desfeita: nunca commit acidental.
  if (FConexao <> nil) and FConexao.InTransaction then
    FConexao.Rollback;
  FConexao.Free;
  inherited;
end;

function TUnidadeTrabalho.Pessoas: IPessoaRepositorio;
begin
  if FPessoas = nil then
    FPessoas := TPessoaRepositorio.Create(FConexao);
  Result := FPessoas;
end;

function TUnidadeTrabalho.Integracoes: IIntegracaoRepositorio;
begin
  if FIntegracoes = nil then
    FIntegracoes := TIntegracaoRepositorio.Create(FConexao);
  Result := FIntegracoes;
end;

procedure TUnidadeTrabalho.IniciarTransacao;
begin
  FConexao.StartTransaction;
end;

procedure TUnidadeTrabalho.Confirmar;
begin
  FConexao.Commit;
end;

procedure TUnidadeTrabalho.Desfazer;
begin
  FConexao.Rollback;
end;

constructor TUnidadeTrabalhoFactory.Create(const AConexaoFactory: IConexaoFactory);
begin
  inherited Create;
  FConexaoFactory := AConexaoFactory;
end;

function TUnidadeTrabalhoFactory.Criar: IUnidadeTrabalho;
begin
  Result := TUnidadeTrabalho.Create(FConexaoFactory);
end;

end.
