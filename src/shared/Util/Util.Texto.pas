unit Util.Texto;

interface

type
  TTextoUtil = class
  public
    class function ApenasDigitos(const AValor: string): string; static;
  end;

implementation

class function TTextoUtil.ApenasDigitos(const AValor: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(AValor) do
    if (AValor[I] >= '0') and (AValor[I] <= '9') then
      Result := Result + AValor[I];
end;

end.
