unit Data.PessoaRepositorio;

interface

uses
  System.Generics.Collections,
  FireDAC.Comp.Client,
  Model.Pessoa,
  Model.Endereco,
  Data.Contratos;

type

  TPessoaRepositorio = class(TInterfacedObject, IPessoaRepositorio)
  private
    FConexao: TFDConnection;
    procedure InserirEndereco(const AEndereco: TEndereco);
    procedure AtualizarEndereco(const AEndereco: TEndereco);
    procedure CarregarEnderecos(const APessoa: TPessoa);
    function ObterProximosIds(const ASequence: string; const AQtd: Integer): TArray<Int64>;
    procedure GravarLotePessoas(const APessoas: TObjectList<TPessoa>; AIni, AFim: Integer);
    procedure GravarLoteEnderecos(const APessoas: TObjectList<TPessoa>; AIni, AFim: Integer);
  public
    constructor Create(const AConexao: TFDConnection);
    procedure Inserir(const AEntidade: TPessoa);
    procedure Atualizar(const AEntidade: TPessoa);
    procedure Excluir(const AId: Int64);
    function ObterPorId(const AId: Int64): TPessoa;
    function Listar: TObjectList<TPessoa>;
    procedure InserirLote(const APessoas: TObjectList<TPessoa>);
    function Existe(const AId: Int64): Boolean;
    function ExisteDocumento(const ADocumentoDigitos: string;
      const AIgnorarIdPessoa: Int64): Boolean;
    function ListarDocumentos: TArray<string>;
  end;

implementation

uses
  System.SysUtils,
  FireDAC.Stan.Param,
  Model.Natureza,
  Model.PessoaFactory;

const
  TAM_LOTE = 1000;

constructor TPessoaRepositorio.Create(const AConexao: TFDConnection);
begin
  inherited Create;
  FConexao := AConexao;
end;

procedure TPessoaRepositorio.Inserir(const AEntidade: TPessoa);
var
  Q: TFDQuery;
  I: Integer;
  Ender: TEndereco;
begin
  if AEntidade.DtRegistro <= 0 then
    AEntidade.DtRegistro := Date;

  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'INSERT INTO pessoa (flnatureza, dsdocumento, nmprimeiro, nmsegundo, dtregistro) ' +
      'VALUES (:flnatureza, :dsdocumento, :nmprimeiro, :nmsegundo, :dtregistro) ' +
      'RETURNING idpessoa';
    Q.ParamByName('flnatureza').AsSmallInt := AEntidade.Natureza.ToInt;
    Q.ParamByName('dsdocumento').AsString := AEntidade.DsDocumento;
    Q.ParamByName('nmprimeiro').AsString := AEntidade.NmPrimeiro;
    Q.ParamByName('nmsegundo').AsString := AEntidade.NmSegundo;
    Q.ParamByName('dtregistro').AsDate := AEntidade.DtRegistro;
    Q.Open;
    AEntidade.IdPessoa := Q.Fields[0].AsLargeInt;
  finally
    Q.Free;
  end;

  for I := 0 to AEntidade.Enderecos.Count - 1 do
  begin
    Ender := AEntidade.Enderecos[I];
    Ender.IdPessoa := AEntidade.IdPessoa;
    InserirEndereco(Ender);
  end;
end;

procedure TPessoaRepositorio.InserirEndereco(const AEndereco: TEndereco);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'INSERT INTO endereco (idpessoa, dscep) VALUES (:idpessoa, :dscep) RETURNING idendereco';
    Q.ParamByName('idpessoa').AsLargeInt := AEndereco.IdPessoa;
    Q.ParamByName('dscep').AsString := AEndereco.DsCep;
    Q.Open;
    AEndereco.IdEndereco := Q.Fields[0].AsLargeInt;
  finally
    Q.Free;
  end;
end;

procedure TPessoaRepositorio.Atualizar(const AEntidade: TPessoa);
var
  Q: TFDQuery;
  I: Integer;
  Ender: TEndereco;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;

    Q.SQL.Text :=
      // dtregistro é a data do cadastro: não é alterada em updates.
      'UPDATE pessoa SET flnatureza = :flnatureza, dsdocumento = :dsdocumento, ' +
      'nmprimeiro = :nmprimeiro, nmsegundo = :nmsegundo ' +
      'WHERE idpessoa = :idpessoa';
    Q.ParamByName('flnatureza').AsSmallInt := AEntidade.Natureza.ToInt;
    Q.ParamByName('dsdocumento').AsString := AEntidade.DsDocumento;
    Q.ParamByName('nmprimeiro').AsString := AEntidade.NmPrimeiro;
    Q.ParamByName('nmsegundo').AsString := AEntidade.NmSegundo;
    Q.ParamByName('idpessoa').AsLargeInt := AEntidade.IdPessoa;
    Q.ExecSQL;
  finally
    Q.Free;
  end;

  for I := 0 to AEntidade.Enderecos.Count - 1 do
  begin
    Ender := AEntidade.Enderecos[I];
    Ender.IdPessoa := AEntidade.IdPessoa;
    if Ender.IdEndereco > 0 then
      AtualizarEndereco(Ender)
    else
      InserirEndereco(Ender);
  end;
end;

procedure TPessoaRepositorio.AtualizarEndereco(const AEndereco: TEndereco);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;

    Q.SQL.Text :=
      'UPDATE endereco SET dscep = :dscep ' +
      // O filtro por idpessoa impede alterar endereço de outra pessoa.
      'WHERE idendereco = :idendereco AND idpessoa = :idpessoa';
    Q.ParamByName('dscep').AsString := AEndereco.DsCep;
    Q.ParamByName('idendereco').AsLargeInt := AEndereco.IdEndereco;
    Q.ParamByName('idpessoa').AsLargeInt := AEndereco.IdPessoa;
    Q.ExecSQL;

    if Q.RowsAffected = 0 then
      raise EArgumentException.CreateFmt(
        'Endereço %d não pertence à pessoa %d.',
        [AEndereco.IdEndereco, AEndereco.IdPessoa]);
  finally
    Q.Free;
  end;
end;

function TPessoaRepositorio.Existe(const AId: Int64): Boolean;
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text := 'SELECT 1 FROM pessoa WHERE idpessoa = :idpessoa';
    Q.ParamByName('idpessoa').AsLargeInt := AId;
    Q.Open;
    Result := not Q.IsEmpty;
  finally
    Q.Free;
  end;
end;

function TPessoaRepositorio.ExisteDocumento(const ADocumentoDigitos: string;
  const AIgnorarIdPessoa: Int64): Boolean;
var
  Q: TFDQuery;
begin

  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'SELECT 1 FROM pessoa ' +
      'WHERE regexp_replace(dsdocumento, ''[^0-9]'', '''', ''g'') = :documento ' +
      '  AND idpessoa <> :ignorar LIMIT 1';
    Q.ParamByName('documento').AsString := ADocumentoDigitos;
    Q.ParamByName('ignorar').AsLargeInt := AIgnorarIdPessoa;
    Q.Open;
    Result := not Q.IsEmpty;
  finally
    Q.Free;
  end;
end;

function TPessoaRepositorio.ListarDocumentos: TArray<string>;
var
  Q: TFDQuery;
  Lista: TList<string>;
begin
  Lista := TList<string>.Create;
  try
    Q := TFDQuery.Create(nil);
    try
      Q.Connection := FConexao;
      Q.SQL.Text :=
        'SELECT regexp_replace(dsdocumento, ''[^0-9]'', '''', ''g'') AS documento ' +
        'FROM pessoa';
      Q.Open;
      while not Q.Eof do
      begin
        Lista.Add(Q.FieldByName('documento').AsString);
        Q.Next;
      end;
    finally
      Q.Free;
    end;
    Result := Lista.ToArray;
  finally
    Lista.Free;
  end;
end;

procedure TPessoaRepositorio.Excluir(const AId: Int64);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;

    Q.SQL.Text := 'DELETE FROM pessoa WHERE idpessoa = :idpessoa';
    Q.ParamByName('idpessoa').AsLargeInt := AId;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

function TPessoaRepositorio.ObterPorId(const AId: Int64): TPessoa;
var
  Q: TFDQuery;
  Pessoa: TPessoa;
begin
  Result := nil;
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'SELECT idpessoa, flnatureza, dsdocumento, nmprimeiro, nmsegundo, dtregistro ' +
      'FROM pessoa WHERE idpessoa = :idpessoa';
    Q.ParamByName('idpessoa').AsLargeInt := AId;
    Q.Open;
    if Q.IsEmpty then
      Exit;

    Pessoa := TPessoaFactory.CriarPorFlNatureza(Q.FieldByName('flnatureza').AsInteger);
    try
      Pessoa.IdPessoa := Q.FieldByName('idpessoa').AsLargeInt;
      Pessoa.DsDocumento := Q.FieldByName('dsdocumento').AsString;
      Pessoa.NmPrimeiro := Q.FieldByName('nmprimeiro').AsString;
      Pessoa.NmSegundo := Q.FieldByName('nmsegundo').AsString;
      if not Q.FieldByName('dtregistro').IsNull then
        Pessoa.DtRegistro := Q.FieldByName('dtregistro').AsDateTime;
      CarregarEnderecos(Pessoa);
      Result := Pessoa;
    except
      Pessoa.Free;
      raise;
    end;
  finally
    Q.Free;
  end;
end;

procedure TPessoaRepositorio.CarregarEnderecos(const APessoa: TPessoa);
var
  Q: TFDQuery;
  Ender: TEndereco;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;

    Q.SQL.Text :=
      'SELECT e.idendereco, e.idpessoa, e.dscep, ei.idendereco AS idintegracao, ' +
      '       ei.dsuf, ei.nmcidade, ei.nmbairro, ei.nmlogradouro, ei.dscomplemento ' +
      'FROM endereco e ' +
      'LEFT JOIN endereco_integracao ei ON ei.idendereco = e.idendereco ' +
      'WHERE e.idpessoa = :idpessoa ORDER BY e.idendereco';
    Q.ParamByName('idpessoa').AsLargeInt := APessoa.IdPessoa;
    Q.Open;
    while not Q.Eof do
    begin
      Ender := TEndereco.Create;
      APessoa.AddEndereco(Ender);
      Ender.IdEndereco := Q.FieldByName('idendereco').AsLargeInt;
      Ender.IdPessoa := Q.FieldByName('idpessoa').AsLargeInt;
      Ender.DsCep := Q.FieldByName('dscep').AsString;
      if not Q.FieldByName('idintegracao').IsNull then
      begin
        Ender.Integracao.IdEndereco := Ender.IdEndereco;
        Ender.Integracao.DsUf := Q.FieldByName('dsuf').AsString;
        Ender.Integracao.NmCidade := Q.FieldByName('nmcidade').AsString;
        Ender.Integracao.NmBairro := Q.FieldByName('nmbairro').AsString;
        Ender.Integracao.NmLogradouro := Q.FieldByName('nmlogradouro').AsString;
        Ender.Integracao.DsComplemento := Q.FieldByName('dscomplemento').AsString;
      end;
      Q.Next;
    end;
  finally
    Q.Free;
  end;
end;

function TPessoaRepositorio.Listar: TObjectList<TPessoa>;
var
  Q: TFDQuery;
  Lista: TObjectList<TPessoa>;
  Pessoa: TPessoa;
begin

  Lista := TObjectList<TPessoa>.Create(True);
  try
    Q := TFDQuery.Create(nil);
    try
      Q.Connection := FConexao;
      Q.SQL.Text :=
        'SELECT idpessoa, flnatureza, dsdocumento, nmprimeiro, nmsegundo, dtregistro ' +
        'FROM pessoa ORDER BY idpessoa';
      Q.Open;
      while not Q.Eof do
      begin
        Pessoa := TPessoaFactory.CriarPorFlNatureza(Q.FieldByName('flnatureza').AsInteger);
        Lista.Add(Pessoa);
        Pessoa.IdPessoa := Q.FieldByName('idpessoa').AsLargeInt;
        Pessoa.DsDocumento := Q.FieldByName('dsdocumento').AsString;
        Pessoa.NmPrimeiro := Q.FieldByName('nmprimeiro').AsString;
        Pessoa.NmSegundo := Q.FieldByName('nmsegundo').AsString;
        if not Q.FieldByName('dtregistro').IsNull then
          Pessoa.DtRegistro := Q.FieldByName('dtregistro').AsDateTime;
        Q.Next;
      end;
    finally
      Q.Free;
    end;
    Result := Lista;
  except
    Lista.Free;
    raise;
  end;
end;

function TPessoaRepositorio.ObterProximosIds(const ASequence: string;
  const AQtd: Integer): TArray<Int64>;
var
  Q: TFDQuery;
  I: Integer;
begin
  SetLength(Result, AQtd);
  if AQtd = 0 then
    Exit;
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;

    Q.SQL.Text :=
      // Ids pré-alocados num único round-trip permitem Array DML puro, sem RETURNING linha a linha.
      // O nome da sequence é constante interna, nunca entrada de usuário.
      'SELECT nextval(''' + ASequence + ''') AS novoid FROM generate_series(1, :n)';
    Q.ParamByName('n').AsInteger := AQtd;
    Q.Open;
    I := 0;
    while not Q.Eof do
    begin
      Result[I] := Q.FieldByName('novoid').AsLargeInt;
      Inc(I);
      Q.Next;
    end;
  finally
    Q.Free;
  end;
end;

procedure TPessoaRepositorio.InserirLote(const APessoas: TObjectList<TPessoa>);
var
  IdsPessoa, IdsEndereco: TArray<Int64>;
  TotalEnderecos, I, J, IdxEnd, Ini, Fim: Integer;
begin
  if (APessoas = nil) or (APessoas.Count = 0) then
    Exit;

  IdsPessoa := ObterProximosIds('pessoa_idpessoa_seq', APessoas.Count);
  TotalEnderecos := 0;
  for I := 0 to APessoas.Count - 1 do
    Inc(TotalEnderecos, APessoas[I].Enderecos.Count);
  IdsEndereco := ObterProximosIds('endereco_idendereco_seq', TotalEnderecos);

  IdxEnd := 0;
  for I := 0 to APessoas.Count - 1 do
  begin
    APessoas[I].IdPessoa := IdsPessoa[I];
    if APessoas[I].DtRegistro <= 0 then
      APessoas[I].DtRegistro := Date;
    for J := 0 to APessoas[I].Enderecos.Count - 1 do
    begin
      APessoas[I].Enderecos[J].IdEndereco := IdsEndereco[IdxEnd];
      APessoas[I].Enderecos[J].IdPessoa := IdsPessoa[I];
      Inc(IdxEnd);
    end;
  end;

  Ini := 0;
  while Ini < APessoas.Count do
  begin
    Fim := Ini + TAM_LOTE - 1;
    if Fim > APessoas.Count - 1 then
      Fim := APessoas.Count - 1;

    // Uma transação por bloco: cada bloco commitado fica consistente, sem transação gigante.
    FConexao.StartTransaction;
    try
      GravarLotePessoas(APessoas, Ini, Fim);
      GravarLoteEnderecos(APessoas, Ini, Fim);
      FConexao.Commit;
    except
      FConexao.Rollback;
      raise;
    end;

    Ini := Fim + 1;
  end;
end;

procedure TPessoaRepositorio.GravarLotePessoas(const APessoas: TObjectList<TPessoa>;
  AIni, AFim: Integer);
var
  Q: TFDQuery;
  N, I: Integer;
  Pessoa: TPessoa;
  PId, PNatureza, PDocumento, PPrimeiro, PSegundo, PRegistro: TFDParam;
begin
  N := AFim - AIni + 1;
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'INSERT INTO pessoa (idpessoa, flnatureza, dsdocumento, nmprimeiro, nmsegundo, dtregistro) ' +
      'VALUES (:idpessoa, :flnatureza, :dsdocumento, :nmprimeiro, :nmsegundo, :dtregistro)';
    Q.Params.ArraySize := N;

    PId := Q.ParamByName('idpessoa');
    PNatureza := Q.ParamByName('flnatureza');
    PDocumento := Q.ParamByName('dsdocumento');
    PPrimeiro := Q.ParamByName('nmprimeiro');
    PSegundo := Q.ParamByName('nmsegundo');
    PRegistro := Q.ParamByName('dtregistro');

    for I := 0 to N - 1 do
    begin
      Pessoa := APessoas[AIni + I];
      PId.AsLargeInts[I] := Pessoa.IdPessoa;
      PNatureza.AsIntegers[I] := Pessoa.Natureza.ToInt;
      PDocumento.AsStrings[I] := Pessoa.DsDocumento;
      PPrimeiro.AsStrings[I] := Pessoa.NmPrimeiro;
      PSegundo.AsStrings[I] := Pessoa.NmSegundo;
      PRegistro.AsDates[I] := Pessoa.DtRegistro;
    end;
    Q.Execute(N, 0);
  finally
    Q.Free;
  end;
end;

procedure TPessoaRepositorio.GravarLoteEnderecos(const APessoas: TObjectList<TPessoa>;
  AIni, AFim: Integer);
var
  Q: TFDQuery;
  I, J, Idx, Total: Integer;
  Pessoa: TPessoa;
  Ender: TEndereco;
  PIdEndereco, PIdPessoa, PCep: TFDParam;
begin
  Total := 0;
  for I := AIni to AFim do
    Inc(Total, APessoas[I].Enderecos.Count);
  if Total = 0 then
    Exit;

  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'INSERT INTO endereco (idendereco, idpessoa, dscep) ' +
      'VALUES (:idendereco, :idpessoa, :dscep)';
    Q.Params.ArraySize := Total;

    PIdEndereco := Q.ParamByName('idendereco');
    PIdPessoa := Q.ParamByName('idpessoa');
    PCep := Q.ParamByName('dscep');

    Idx := 0;
    for I := AIni to AFim do
    begin
      Pessoa := APessoas[I];
      for J := 0 to Pessoa.Enderecos.Count - 1 do
      begin
        Ender := Pessoa.Enderecos[J];
        PIdEndereco.AsLargeInts[Idx] := Ender.IdEndereco;
        PIdPessoa.AsLargeInts[Idx] := Ender.IdPessoa;
        PCep.AsStrings[Idx] := Ender.DsCep;
        Inc(Idx);
      end;
    end;
    Q.Execute(Total, 0);
  finally
    Q.Free;
  end;
end;

end.
