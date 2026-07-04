unit Model.Endereco;

interface

type

  TEnderecoIntegracao = class
  private
    FIdEndereco: Int64;
    FDsUf: string;
    FNmCidade: string;
    FNmBairro: string;
    FNmLogradouro: string;
    FDsComplemento: string;
  public
    property IdEndereco: Int64 read FIdEndereco write FIdEndereco;
    property DsUf: string read FDsUf write FDsUf;
    property NmCidade: string read FNmCidade write FNmCidade;
    property NmBairro: string read FNmBairro write FNmBairro;
    property NmLogradouro: string read FNmLogradouro write FNmLogradouro;
    property DsComplemento: string read FDsComplemento write FDsComplemento;
  end;

  TEndereco = class
  private
    FIdEndereco: Int64;
    FIdPessoa: Int64;
    FDsCep: string;
    FIntegracao: TEnderecoIntegracao;
    function GetIntegracao: TEnderecoIntegracao;
    function GetTemIntegracao: Boolean;
  public
    destructor Destroy; override;

    function CepSomenteDigitos: string;
    function PossuiCep: Boolean;

    property IdEndereco: Int64 read FIdEndereco write FIdEndereco;
    property IdPessoa: Int64 read FIdPessoa write FIdPessoa;
    property DsCep: string read FDsCep write FDsCep;
    property TemIntegracao: Boolean read GetTemIntegracao;
    property Integracao: TEnderecoIntegracao read GetIntegracao;
  end;

implementation

uses
  Util.Texto;

destructor TEndereco.Destroy;
begin
  FIntegracao.Free;
  inherited;
end;

function TEndereco.GetIntegracao: TEnderecoIntegracao;
begin

  if FIntegracao = nil then
    FIntegracao := TEnderecoIntegracao.Create;
  Result := FIntegracao;
end;

function TEndereco.GetTemIntegracao: Boolean;
begin
  Result := FIntegracao <> nil;
end;

function TEndereco.CepSomenteDigitos: string;
begin
  Result := TTextoUtil.ApenasDigitos(FDsCep);
end;

function TEndereco.PossuiCep: Boolean;
begin
  Result := CepSomenteDigitos <> '';
end;

end.
