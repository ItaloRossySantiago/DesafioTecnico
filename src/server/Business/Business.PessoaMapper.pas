unit Business.PessoaMapper;

interface

uses
  DTO.Pessoa,
  Model.Pessoa;

type

  TPessoaMapper = class
  public
    class function DtoParaModel(const ADto: TPessoaDTO): TPessoa; static;
    class function ModelParaDto(const AModel: TPessoa): TPessoaDTO; static;
  end;

implementation

uses
  Model.Endereco,
  Model.Natureza,
  Model.PessoaFactory;

class function TPessoaMapper.DtoParaModel(const ADto: TPessoaDTO): TPessoa;
var
  Pessoa: TPessoa;
  I: Integer;
  Ender: TEndereco;
  EnderDto: TEnderecoDTO;
begin
  Pessoa := TPessoaFactory.CriarPorFlNatureza(ADto.FlNatureza);
  try
    Pessoa.IdPessoa := ADto.IdPessoa;
    Pessoa.DsDocumento := ADto.Documento;
    Pessoa.NmPrimeiro := ADto.PrimeiroNome;
    Pessoa.NmSegundo := ADto.SegundoNome;

    for I := 0 to ADto.Enderecos.Count - 1 do
    begin
      EnderDto := ADto.Enderecos[I];
      Ender := TEndereco.Create;
      Pessoa.AddEndereco(Ender);
      Ender.IdEndereco := EnderDto.IdEndereco;
      Ender.DsCep := EnderDto.Cep;
    end;
    Result := Pessoa;
  except
    Pessoa.Free;
    raise;
  end;
end;

class function TPessoaMapper.ModelParaDto(const AModel: TPessoa): TPessoaDTO;
var
  Dto: TPessoaDTO;
  I: Integer;
  Ender: TEndereco;
  EnderDto: TEnderecoDTO;
begin
  Dto := TPessoaDTO.Create;
  try
    Dto.IdPessoa := AModel.IdPessoa;
    Dto.FlNatureza := AModel.Natureza.ToInt;
    Dto.Documento := AModel.DsDocumento;
    Dto.PrimeiroNome := AModel.NmPrimeiro;
    Dto.SegundoNome := AModel.NmSegundo;
    Dto.DataRegistro := AModel.DtRegistro;
    for I := 0 to AModel.Enderecos.Count - 1 do
    begin
      Ender := AModel.Enderecos[I];
      EnderDto := Dto.AddEndereco;
      EnderDto.IdEndereco := Ender.IdEndereco;
      EnderDto.Cep := Ender.DsCep;
      if Ender.TemIntegracao then
      begin
        EnderDto.Integracao.Uf := Ender.Integracao.DsUf;
        EnderDto.Integracao.Cidade := Ender.Integracao.NmCidade;
        EnderDto.Integracao.Bairro := Ender.Integracao.NmBairro;
        EnderDto.Integracao.Logradouro := Ender.Integracao.NmLogradouro;
        EnderDto.Integracao.Complemento := Ender.Integracao.DsComplemento;
      end;
    end;
    Result := Dto;
  except
    Dto.Free;
    raise;
  end;
end;

end.
