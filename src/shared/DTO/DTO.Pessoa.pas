unit DTO.Pessoa;

interface

uses
  System.Generics.Collections;

type

  TEnderecoIntegracaoDTO = class
  private
    FUf: string;
    FCidade: string;
    FBairro: string;
    FLogradouro: string;
    FComplemento: string;
  public
    property Uf: string read FUf write FUf;
    property Cidade: string read FCidade write FCidade;
    property Bairro: string read FBairro write FBairro;
    property Logradouro: string read FLogradouro write FLogradouro;
    property Complemento: string read FComplemento write FComplemento;
  end;

  TEnderecoDTO = class
  private
    FIdEndereco: Int64;
    FCep: string;
    FIntegracao: TEnderecoIntegracaoDTO;
    function GetIntegracao: TEnderecoIntegracaoDTO;
    function GetTemIntegracao: Boolean;
  public
    destructor Destroy; override;
    property IdEndereco: Int64 read FIdEndereco write FIdEndereco;
    property Cep: string read FCep write FCep;
    property TemIntegracao: Boolean read GetTemIntegracao;
    property Integracao: TEnderecoIntegracaoDTO read GetIntegracao;
  end;

  TPessoaDTO = class
  private
    FIdPessoa: Int64;
    FFlNatureza: SmallInt;
    FDocumento: string;
    FPrimeiroNome: string;
    FSegundoNome: string;
    FDataRegistro: TDate;
    FEnderecos: TObjectList<TEnderecoDTO>;
  public
    constructor Create;
    destructor Destroy; override;
    function AddEndereco: TEnderecoDTO;

    property IdPessoa: Int64 read FIdPessoa write FIdPessoa;
    property FlNatureza: SmallInt read FFlNatureza write FFlNatureza;
    property Documento: string read FDocumento write FDocumento;
    property PrimeiroNome: string read FPrimeiroNome write FPrimeiroNome;
    property SegundoNome: string read FSegundoNome write FSegundoNome;
    property DataRegistro: TDate read FDataRegistro write FDataRegistro;
    property Enderecos: TObjectList<TEnderecoDTO> read FEnderecos;
  end;

implementation

destructor TEnderecoDTO.Destroy;
begin
  FIntegracao.Free;
  inherited;
end;

function TEnderecoDTO.GetIntegracao: TEnderecoIntegracaoDTO;
begin

  if FIntegracao = nil then
    FIntegracao := TEnderecoIntegracaoDTO.Create;
  Result := FIntegracao;
end;

function TEnderecoDTO.GetTemIntegracao: Boolean;
begin
  Result := FIntegracao <> nil;
end;

constructor TPessoaDTO.Create;
begin
  inherited Create;
  FEnderecos := TObjectList<TEnderecoDTO>.Create(True);
end;

destructor TPessoaDTO.Destroy;
begin
  FEnderecos.Free;
  inherited;
end;

function TPessoaDTO.AddEndereco: TEnderecoDTO;
begin
  Result := TEnderecoDTO.Create;
  FEnderecos.Add(Result);
end;

end.
