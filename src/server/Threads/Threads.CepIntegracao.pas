unit Threads.CepIntegracao;

interface

uses
  System.Classes,
  System.SyncObjs,
  System.Generics.Collections,
  Data.Contratos,
  Threads.ViaCepClient;

type
  TCepIntegracaoResultado = record
    Processados: Integer;
    Sucesso: Integer;
    Falha: Integer;
    Erro: string;
  end;

  ICepIntegracaoService = interface
    ['{5B7A2C10-0300-4E21-9E10-100000000300}']
    function AtualizarPendentes: TCepIntegracaoResultado;
  end;

  TContadores = class
  private
    FSucesso: Integer;
    FFalha: Integer;
    FLock: TCriticalSection;
    FPrimeiroErro: string;
  public
    constructor Create;
    destructor Destroy; override;
    procedure IncSucesso;
    procedure IncFalha;

    procedure RegistrarErro(const AMensagem: string);
    function PrimeiroErro: string;
    property Sucesso: Integer read FSucesso;
    property Falha: Integer read FFalha;
  end;

  TCepWorker = class(TThread)
  private
    FFila: TThreadedQueue<TEnderecoPendente>;
    FUowFactory: IUnidadeTrabalhoFactory;
    FViaCep: IViaCepClient;
    FContadores: TContadores;
  protected
    procedure Execute; override;
  public
    constructor Create(const AFila: TThreadedQueue<TEnderecoPendente>;
      const AUowFactory: IUnidadeTrabalhoFactory; const AViaCep: IViaCepClient;
      const AContadores: TContadores);
  end;

  TCepIntegracaoService = class(TInterfacedObject, ICepIntegracaoService)
  private
    FUowFactory: IUnidadeTrabalhoFactory;
    FViaCep: IViaCepClient;
    FQtdThreads: Integer;
  public
    constructor Create(const AUowFactory: IUnidadeTrabalhoFactory;
      const AViaCep: IViaCepClient; const AQtdThreads: Integer = 8);
    function AtualizarPendentes: TCepIntegracaoResultado;
  end;

implementation

uses
  System.SysUtils,
  Model.Endereco,
  Util.Texto;

constructor TContadores.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
end;

destructor TContadores.Destroy;
begin
  FLock.Free;
  inherited;
end;

procedure TContadores.IncSucesso;
begin
  TInterlocked.Increment(FSucesso);
end;

procedure TContadores.IncFalha;
begin
  TInterlocked.Increment(FFalha);
end;

procedure TContadores.RegistrarErro(const AMensagem: string);
begin
  FLock.Enter;
  try
    if FPrimeiroErro = '' then
      FPrimeiroErro := AMensagem;
  finally
    FLock.Leave;
  end;
end;

function TContadores.PrimeiroErro: string;
begin
  FLock.Enter;
  try
    Result := FPrimeiroErro;
  finally
    FLock.Leave;
  end;
end;

constructor TCepWorker.Create(const AFila: TThreadedQueue<TEnderecoPendente>;
  const AUowFactory: IUnidadeTrabalhoFactory; const AViaCep: IViaCepClient;
  const AContadores: TContadores);
begin
  FFila := AFila;
  FUowFactory := AUowFactory;
  FViaCep := AViaCep;
  FContadores := AContadores;
  FreeOnTerminate := False; // o coordenador faz WaitFor e Free
  inherited Create(False);
end;

procedure TCepWorker.Execute;
var
  Uow: IUnidadeTrabalho;
  Repositorio: IIntegracaoRepositorio;
  Item: TEnderecoPendente;
  Resultado: TViaCepResultado;
  Cep: string;
  Integracao: TEnderecoIntegracao;
begin

  // Conexão FireDAC não é compartilhável entre threads: cada worker cria a sua dentro do Execute.
  Uow := FUowFactory.Criar;
  Repositorio := Uow.Integracoes;

  while FFila.PopItem(Item) = wrSignaled do
  begin
    // Sentinela de encerramento (idendereco=0). Não dá para confiar no
    // TWaitResult: com a fila vazia e desligada, PopItem retorna wrSignaled
    // com item zerado em vez de wrAbandoned — sem a sentinela o worker entra
    // em loop infinito e o WaitFor do coordenador nunca retorna.
    if Item.IdEndereco = 0 then
      Break;
    try
      Cep := TTextoUtil.ApenasDigitos(Item.Cep);
      if Length(Cep) <> 8 then
      begin
        FContadores.IncFalha;
        Continue;
      end;

      Resultado := FViaCep.Consultar(Cep);
      if not Resultado.Encontrado then
      begin
        FContadores.IncFalha;
        Continue;
      end;

      Integracao := TEnderecoIntegracao.Create;
      try

        // Truncado no tamanho das colunas para não perder o item por campo maior.
        Integracao.IdEndereco := Item.IdEndereco;
        Integracao.DsUf := Copy(Resultado.Uf, 1, 50);
        Integracao.NmCidade := Copy(Resultado.Cidade, 1, 100);
        Integracao.NmBairro := Copy(Resultado.Bairro, 1, 50);
        Integracao.NmLogradouro := Copy(Resultado.Logradouro, 1, 100);
        Integracao.DsComplemento := Copy(Resultado.Complemento, 1, 100);
        Repositorio.Gravar(Integracao);
        FContadores.IncSucesso;
      finally
        Integracao.Free;
      end;
    except

      // Falha de um item não derruba o lote; a primeira mensagem vira o diagnóstico do resumo.
      on E: Exception do
      begin
        FContadores.RegistrarErro(E.ClassName + ': ' + E.Message);
        FContadores.IncFalha;
      end;
    end;
  end;
end;

constructor TCepIntegracaoService.Create(const AUowFactory: IUnidadeTrabalhoFactory;
  const AViaCep: IViaCepClient; const AQtdThreads: Integer);
begin
  inherited Create;
  FUowFactory := AUowFactory;
  FViaCep := AViaCep;
  if AQtdThreads < 1 then
    FQtdThreads := 1
  else
    FQtdThreads := AQtdThreads;
end;

function TCepIntegracaoService.AtualizarPendentes: TCepIntegracaoResultado;
var
  Uow: IUnidadeTrabalho;
  Pendentes: TArray<TEnderecoPendente>;
  Fila: TThreadedQueue<TEnderecoPendente>;
  Contadores: TContadores;
  Workers: array of TCepWorker;
  Sentinela: TEnderecoPendente;
  QtdWorkers, I: Integer;
begin
  Uow := FUowFactory.Criar;
  Pendentes := Uow.Integracoes.ListarPendentes;
  Uow := nil; // libera a conexão da listagem antes de disparar o pool

  Result.Processados := Length(Pendentes);
  Result.Sucesso := 0;
  Result.Falha := 0;
  Result.Erro := '';
  if Length(Pendentes) = 0 then
    Exit;

  // Não adianta worker sem item: com poucos pendentes o pool encolhe.
  if FQtdThreads > Length(Pendentes) then
    QtdWorkers := Length(Pendentes)
  else
    QtdWorkers := FQtdThreads;

  Fila := TThreadedQueue<TEnderecoPendente>.Create(Length(Pendentes) + QtdWorkers);
  Contadores := TContadores.Create;
  try
    for I := 0 to High(Pendentes) do
      Fila.PushItem(Pendentes[I]);

    // Uma sentinela (idendereco=0) por worker encerra o consumo de forma
    // determinística: cada worker consome no máximo uma e termina.
    Sentinela.IdEndereco := 0;
    Sentinela.Cep := '';
    for I := 1 to QtdWorkers do
      Fila.PushItem(Sentinela);
    Fila.DoShutDown;

    SetLength(Workers, QtdWorkers);
    for I := 0 to QtdWorkers - 1 do
      Workers[I] := nil;
    try
      for I := 0 to QtdWorkers - 1 do
        Workers[I] := TCepWorker.Create(Fila, FUowFactory, FViaCep, Contadores);
      for I := 0 to QtdWorkers - 1 do
        if Workers[I] <> nil then
          Workers[I].WaitFor;
    finally
      for I := 0 to QtdWorkers - 1 do
        Workers[I].Free;
    end;

    Result.Sucesso := Contadores.Sucesso;
    Result.Falha := Contadores.Falha;
    Result.Erro := Contadores.PrimeiroErro;
  finally
    Contadores.Free;
    Fila.Free;
  end;
end;

end.
