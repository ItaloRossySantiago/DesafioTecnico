unit Model.Pessoa;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Model.Natureza,
  Model.Endereco;

type

  TPessoa = class abstract
  private
    FIdPessoa: Int64;
    FDsDocumento: string;
    FNmPrimeiro: string;
    FNmSegundo: string;
    FDtRegistro: TDate;
    FEnderecos: TObjectList<TEndereco>;
    procedure SetDsDocumento(const AValor: string);
    procedure SetNmPrimeiro(const AValor: string);
    procedure SetNmSegundo(const AValor: string);
  public
    constructor Create;
    destructor Destroy; override;

    function Natureza: TNatureza; virtual; abstract;
    function ValidarDocumento: Boolean; virtual; abstract;

    function PossuiEndereco: Boolean;
    function AddEndereco(const AEndereco: TEndereco): TEndereco;

    property IdPessoa: Int64 read FIdPessoa write FIdPessoa;

    property DsDocumento: string read FDsDocumento write SetDsDocumento;
    property NmPrimeiro: string read FNmPrimeiro write SetNmPrimeiro;
    property NmSegundo: string read FNmSegundo write SetNmSegundo;
    property DtRegistro: TDate read FDtRegistro write FDtRegistro;
    property Enderecos: TObjectList<TEndereco> read FEnderecos;
  end;

  TPessoaFisica = class(TPessoa)
  public
    function Natureza: TNatureza; override;
    function ValidarDocumento: Boolean; override;
  end;

  TPessoaJuridica = class(TPessoa)
  public
    function Natureza: TNatureza; override;
    function ValidarDocumento: Boolean; override;
  end;

implementation

uses
  Util.Texto,
  Util.Documento;

constructor TPessoa.Create;
begin
  inherited Create;

  FEnderecos := TObjectList<TEndereco>.Create(True);
end;

destructor TPessoa.Destroy;
begin
  FEnderecos.Free;
  inherited;
end;

procedure TPessoa.SetDsDocumento(const AValor: string);
begin
  FDsDocumento := TTextoUtil.ApenasDigitos(AValor);
end;

procedure TPessoa.SetNmPrimeiro(const AValor: string);
begin
  FNmPrimeiro := Trim(AValor);
end;

procedure TPessoa.SetNmSegundo(const AValor: string);
begin
  FNmSegundo := Trim(AValor);
end;

function TPessoa.PossuiEndereco: Boolean;
begin
  Result := FEnderecos.Count > 0;
end;

function TPessoa.AddEndereco(const AEndereco: TEndereco): TEndereco;
begin
  FEnderecos.Add(AEndereco);
  Result := AEndereco;
end;

function TPessoaFisica.Natureza: TNatureza;
begin
  Result := tnFisica;
end;

function TPessoaFisica.ValidarDocumento: Boolean;
begin
  Result := TDocumentoUtil.ValidarCPF(FDsDocumento);
end;

function TPessoaJuridica.Natureza: TNatureza;
begin
  Result := tnJuridica;
end;

function TPessoaJuridica.ValidarDocumento: Boolean;
begin
  Result := TDocumentoUtil.ValidarCNPJ(FDsDocumento);
end;

end.
