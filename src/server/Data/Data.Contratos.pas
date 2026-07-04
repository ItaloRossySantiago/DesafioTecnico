unit Data.Contratos;

interface

uses
  System.Generics.Collections,
  Model.Pessoa,
  Model.Endereco;

type

  TEnderecoPendente = record
    IdEndereco: Int64;
    Cep: string;
  end;

  IRepositorio<T: class> = interface
    procedure Inserir(const AEntidade: T);
    procedure Atualizar(const AEntidade: T);
    procedure Excluir(const AId: Int64);
    function ObterPorId(const AId: Int64): T;
    function Listar: TObjectList<T>;
  end;

  IPessoaRepositorio = interface(IRepositorio<TPessoa>)
    ['{5B7A2C10-0001-4E21-9E10-100000000001}']
    procedure InserirLote(const APessoas: TObjectList<TPessoa>);
    function Existe(const AId: Int64): Boolean;

    // AIgnorarIdPessoa exclui a própria pessoa no update (0 no insert).
    function ExisteDocumento(const ADocumentoDigitos: string;
      const AIgnorarIdPessoa: Int64): Boolean;

    function ListarDocumentos: TArray<string>;
  end;

  IIntegracaoRepositorio = interface
    ['{5B7A2C10-0002-4E21-9E10-100000000002}']
    function ListarPendentes: TArray<TEnderecoPendente>;
    procedure Gravar(const AIntegracao: TEnderecoIntegracao);
  end;

  IUnidadeTrabalho = interface
    ['{5B7A2C10-0004-4E21-9E10-100000000004}']
    function Pessoas: IPessoaRepositorio;
    function Integracoes: IIntegracaoRepositorio;
    procedure IniciarTransacao;
    procedure Confirmar;
    procedure Desfazer;
  end;

  IUnidadeTrabalhoFactory = interface
    ['{5B7A2C10-0005-4E21-9E10-100000000005}']
    function Criar: IUnidadeTrabalho;
  end;

implementation

end.
