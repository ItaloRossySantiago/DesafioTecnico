unit Model.PessoaFactory;

interface

uses
  Model.Pessoa,
  Model.Natureza;

type

  TPessoaFactory = class
  public
    class function CriarPorNatureza(const ANatureza: TNatureza): TPessoa; static;
    class function CriarPorFlNatureza(const AFlNatureza: SmallInt): TPessoa; static;
  end;

implementation

uses
  System.SysUtils;

class function TPessoaFactory.CriarPorNatureza(const ANatureza: TNatureza): TPessoa;
begin
  case ANatureza of
    tnFisica:   Result := TPessoaFisica.Create;
    tnJuridica: Result := TPessoaJuridica.Create;
  else
    raise EArgumentException.CreateFmt(
      'Natureza de pessoa inválida: %d', [ANatureza.ToInt]);
  end;
end;

class function TPessoaFactory.CriarPorFlNatureza(const AFlNatureza: SmallInt): TPessoa;
begin
  Result := CriarPorNatureza(TNatureza.FromInt(AFlNatureza));
end;

end.
