unit Model.Natureza;

interface

type

  // Ordinais fixos casam com a coluna flnatureza no banco: 1 física, 2 jurídica.
  TNatureza = (tnDesconhecida = 0, tnFisica = 1, tnJuridica = 2);

  TNaturezaHelper = record helper for TNatureza
    function ToInt: SmallInt;
    class function FromInt(const AValor: SmallInt): TNatureza; static;
  end;

implementation

function TNaturezaHelper.ToInt: SmallInt;
begin
  Result := SmallInt(Ord(Self));
end;

class function TNaturezaHelper.FromInt(const AValor: SmallInt): TNatureza;
begin
  case AValor of
    1: Result := tnFisica;
    2: Result := tnJuridica;
  else
    Result := tnDesconhecida;
  end;
end;

end.
