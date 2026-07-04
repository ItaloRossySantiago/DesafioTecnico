unit Business.Contratos;

interface

uses
  System.Generics.Collections,
  DTO.Pessoa;

type

  TResultadoLote = record
    Inseridos: Integer;
    Duplicados: Integer;
  end;

  IPessoaService = interface
    ['{5B7A2C10-0100-4E21-9E10-100000000100}']
    function Inserir(const ADto: TPessoaDTO): Int64;
    procedure Atualizar(const AId: Int64; const ADto: TPessoaDTO);
    procedure Excluir(const AId: Int64);
    function ObterPorId(const AId: Int64): TPessoaDTO;
    function Listar: TObjectList<TPessoaDTO>;
    function InserirLote(const ADtos: TObjectList<TPessoaDTO>): TResultadoLote;
  end;

implementation

end.
