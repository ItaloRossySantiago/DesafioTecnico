unit Business.PessoaService;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  DTO.Pessoa,
  Model.Pessoa,
  Data.Contratos,
  Business.Contratos;

type

  TPessoaService = class(TInterfacedObject, IPessoaService)
  private
    FUowFactory: IUnidadeTrabalhoFactory;
    procedure ValidarPessoa(const APessoa: TPessoa);

    procedure ExecutarEmTransacao(const AAcao: TProc<IUnidadeTrabalho>);
  public
    constructor Create(const AUowFactory: IUnidadeTrabalhoFactory);
    function Inserir(const ADto: TPessoaDTO): Int64;
    procedure Atualizar(const AId: Int64; const ADto: TPessoaDTO);
    procedure Excluir(const AId: Int64);
    function ObterPorId(const AId: Int64): TPessoaDTO;
    function Listar: TObjectList<TPessoaDTO>;
    function InserirLote(const ADtos: TObjectList<TPessoaDTO>): TResultadoLote;
  end;

implementation

uses
  Model.Endereco,
  Business.PessoaMapper,
  Business.Excecoes;

constructor TPessoaService.Create(const AUowFactory: IUnidadeTrabalhoFactory);
begin
  inherited Create;
  FUowFactory := AUowFactory;
end;

procedure TPessoaService.ValidarPessoa(const APessoa: TPessoa);
const
  TAM_MAX_NOME = 100;
var
  I: Integer;
  Endereco: TEndereco;
  CepDigitos: string;
begin
  if APessoa.NmPrimeiro = '' then
    raise EValidacao.Create('O primeiro nome é obrigatório.');
  if APessoa.NmSegundo = '' then
    raise EValidacao.Create('O segundo nome é obrigatório.');

  if Length(APessoa.NmPrimeiro) > TAM_MAX_NOME then
    raise EValidacao.CreateFmt('O primeiro nome excede %d caracteres.', [TAM_MAX_NOME]);
  if Length(APessoa.NmSegundo) > TAM_MAX_NOME then
    raise EValidacao.CreateFmt('O segundo nome excede %d caracteres.', [TAM_MAX_NOME]);
  if APessoa.DsDocumento = '' then
    raise EValidacao.Create('O documento é obrigatório.');
  if not APessoa.ValidarDocumento then
    raise EValidacao.Create('Documento inválido para a natureza informada.');
  if not APessoa.PossuiEndereco then
    raise EValidacao.Create('A pessoa deve possuir ao menos um endereço.');

  for I := 0 to APessoa.Enderecos.Count - 1 do
  begin
    Endereco := APessoa.Enderecos[I];
    CepDigitos := Endereco.CepSomenteDigitos;
    if (Trim(Endereco.DsCep) <> '') and (Length(CepDigitos) <> 8) then
      raise EValidacao.CreateFmt(
        'CEP inválido no endereço %d: informe 8 dígitos ou deixe vazio.', [I + 1]);
    Endereco.DsCep := CepDigitos;
  end;
end;

// Ciclo transacional único: executa e confirma; qualquer exceção desfaz e relança.
procedure TPessoaService.ExecutarEmTransacao(const AAcao: TProc<IUnidadeTrabalho>);
var
  Uow: IUnidadeTrabalho;
begin
  Uow := FUowFactory.Criar;
  Uow.IniciarTransacao;
  try
    AAcao(Uow);
    Uow.Confirmar;
  except
    Uow.Desfazer;
    raise;
  end;
end;

function TPessoaService.Inserir(const ADto: TPessoaDTO): Int64;
var
  Pessoa: TPessoa;
begin
  Pessoa := TPessoaMapper.DtoParaModel(ADto);
  try
    ValidarPessoa(Pessoa);

    ExecutarEmTransacao(
      procedure(AUow: IUnidadeTrabalho)
      begin
        // Pessoa e endereços entram na mesma transação: não fica pessoa sem endereço.
        if AUow.Pessoas.ExisteDocumento(Pessoa.DsDocumento, 0) then
          raise EConflito.Create(
            'Já existe uma pessoa cadastrada com este documento.');
        AUow.Pessoas.Inserir(Pessoa);
      end);
    Result := Pessoa.IdPessoa;
  finally
    Pessoa.Free;
  end;
end;

procedure TPessoaService.Atualizar(const AId: Int64; const ADto: TPessoaDTO);
var
  Pessoa: TPessoa;
begin
  Pessoa := TPessoaMapper.DtoParaModel(ADto);
  try
    Pessoa.IdPessoa := AId;
    ValidarPessoa(Pessoa);
    ExecutarEmTransacao(
      procedure(AUow: IUnidadeTrabalho)
      begin
        if not AUow.Pessoas.Existe(AId) then
          raise ENaoEncontrado.CreateFmt('Pessoa %d não encontrada.', [AId]);

        // Ignora a própria pessoa, senão todo update conflitaria.
        if AUow.Pessoas.ExisteDocumento(Pessoa.DsDocumento, AId) then
          raise EConflito.Create(
            'Já existe outra pessoa cadastrada com este documento.');
        AUow.Pessoas.Atualizar(Pessoa);
      end);
  finally
    Pessoa.Free;
  end;
end;

procedure TPessoaService.Excluir(const AId: Int64);
begin
  ExecutarEmTransacao(
    procedure(AUow: IUnidadeTrabalho)
    begin
      if not AUow.Pessoas.Existe(AId) then
        raise ENaoEncontrado.CreateFmt('Pessoa %d não encontrada.', [AId]);
      AUow.Pessoas.Excluir(AId);
    end);
end;

function TPessoaService.ObterPorId(const AId: Int64): TPessoaDTO;
var
  Uow: IUnidadeTrabalho;
  Pessoa: TPessoa;
begin
  Uow := FUowFactory.Criar;
  Pessoa := Uow.Pessoas.ObterPorId(AId);
  if Pessoa = nil then
    raise ENaoEncontrado.CreateFmt('Pessoa %d não encontrada.', [AId]);
  try
    Result := TPessoaMapper.ModelParaDto(Pessoa);
  finally
    Pessoa.Free;
  end;
end;

function TPessoaService.Listar: TObjectList<TPessoaDTO>;
var
  Uow: IUnidadeTrabalho;
  Modelos: TObjectList<TPessoa>;
  Dtos: TObjectList<TPessoaDTO>;
  I: Integer;
begin
  Dtos := TObjectList<TPessoaDTO>.Create(True);
  try
    Uow := FUowFactory.Criar;
    Modelos := Uow.Pessoas.Listar;
    try
      for I := 0 to Modelos.Count - 1 do
        Dtos.Add(TPessoaMapper.ModelParaDto(Modelos[I]));
    finally
      Modelos.Free;
    end;
    Result := Dtos;
  except
    Dtos.Free;
    raise;
  end;
end;

function TPessoaService.InserirLote(const ADtos: TObjectList<TPessoaDTO>): TResultadoLote;
var
  Modelos: TObjectList<TPessoa>;
  ParaInserir: TObjectList<TPessoa>;
  Documentos: TDictionary<string, Boolean>;
  Uow: IUnidadeTrabalho;
  Pessoa: TPessoa;
  Documento: string;
  I: Integer;
begin
  Result.Inseridos := 0;
  Result.Duplicados := 0;

  Modelos := TObjectList<TPessoa>.Create(True);
  try
    // Valida todos antes de gravar: um registro inválido rejeita o lote inteiro.
    for I := 0 to ADtos.Count - 1 do
    begin
      Pessoa := TPessoaMapper.DtoParaModel(ADtos[I]);
      Modelos.Add(Pessoa);
      ValidarPessoa(Pessoa);
    end;

    Uow := FUowFactory.Criar;

    // Snapshot único dos documentos + dicionário em memória: cobre duplicado dentro do
    // próprio lote sem um SELECT por linha; o índice único do banco cobre a corrida.
    Documentos := TDictionary<string, Boolean>.Create;

    // A sublista não é dona dos objetos: eles pertencem a Modelos.
    ParaInserir := TObjectList<TPessoa>.Create(False);
    try
      for Documento in Uow.Pessoas.ListarDocumentos do
        Documentos.AddOrSetValue(Documento, True);

      for I := 0 to Modelos.Count - 1 do
      begin
        Pessoa := Modelos[I];
        if Documentos.ContainsKey(Pessoa.DsDocumento) then
          Inc(Result.Duplicados)
        else
        begin
          Documentos.Add(Pessoa.DsDocumento, True);
          ParaInserir.Add(Pessoa);
        end;
      end;

      if ParaInserir.Count > 0 then
        Uow.Pessoas.InserirLote(ParaInserir);
      Result.Inseridos := ParaInserir.Count;
    finally
      ParaInserir.Free;
      Documentos.Free;
    end;
  finally
    Modelos.Free;
  end;
end;

end.
