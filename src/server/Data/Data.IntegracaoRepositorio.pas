unit Data.IntegracaoRepositorio;

interface

uses
  FireDAC.Comp.Client,
  Model.Endereco,
  Data.Contratos;

type

  TIntegracaoRepositorio = class(TInterfacedObject, IIntegracaoRepositorio)
  private
    FConexao: TFDConnection;
  public
    constructor Create(const AConexao: TFDConnection);
    function ListarPendentes: TArray<TEnderecoPendente>;
    procedure Gravar(const AIntegracao: TEnderecoIntegracao);
  end;

implementation

uses
  System.Generics.Collections;

constructor TIntegracaoRepositorio.Create(const AConexao: TFDConnection);
begin
  inherited Create;
  FConexao := AConexao;
end;

function TIntegracaoRepositorio.ListarPendentes: TArray<TEnderecoPendente>;
var
  Q: TFDQuery;
  Lista: TList<TEnderecoPendente>;
  Item: TEnderecoPendente;
begin

  // Coleta em lista: RecordCount não é confiável com fetch incremental.
  Lista := TList<TEnderecoPendente>.Create;
  try
    Q := TFDQuery.Create(nil);
    try
      Q.Connection := FConexao;

      // Sem o filtro ei.idendereco IS NULL a rotina reprocessaria todos os endereços.
      Q.SQL.Text :=
        'SELECT e.idendereco, e.dscep ' +
        'FROM endereco e ' +
        'LEFT JOIN endereco_integracao ei ON ei.idendereco = e.idendereco ' +
        'WHERE e.dscep IS NOT NULL AND e.dscep <> '''' ' +
        '  AND ei.idendereco IS NULL ' +
        'ORDER BY e.idendereco';
      Q.Open;
      while not Q.Eof do
      begin
        Item.IdEndereco := Q.FieldByName('idendereco').AsLargeInt;
        Item.Cep := Q.FieldByName('dscep').AsString;
        Lista.Add(Item);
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

procedure TIntegracaoRepositorio.Gravar(const AIntegracao: TEnderecoIntegracao);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;

    // UPSERT pela PK idendereco: reexecutar a rotina atualiza em vez de duplicar.
    Q.SQL.Text :=
      'INSERT INTO endereco_integracao ' +
      '  (idendereco, dsuf, nmcidade, nmbairro, nmlogradouro, dscomplemento) ' +
      'VALUES (:idendereco, :dsuf, :nmcidade, :nmbairro, :nmlogradouro, :dscomplemento) ' +
      'ON CONFLICT (idendereco) DO UPDATE SET ' +
      '  dsuf = EXCLUDED.dsuf, nmcidade = EXCLUDED.nmcidade, ' +
      '  nmbairro = EXCLUDED.nmbairro, nmlogradouro = EXCLUDED.nmlogradouro, ' +
      '  dscomplemento = EXCLUDED.dscomplemento';
    Q.ParamByName('idendereco').AsLargeInt := AIntegracao.IdEndereco;
    Q.ParamByName('dsuf').AsString := AIntegracao.DsUf;
    Q.ParamByName('nmcidade').AsString := AIntegracao.NmCidade;
    Q.ParamByName('nmbairro').AsString := AIntegracao.NmBairro;
    Q.ParamByName('nmlogradouro').AsString := AIntegracao.NmLogradouro;
    Q.ParamByName('dscomplemento').AsString := AIntegracao.DsComplemento;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

end.
