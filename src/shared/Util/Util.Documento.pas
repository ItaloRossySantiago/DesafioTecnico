unit Util.Documento;

interface

type

  TDocumentoUtil = class
  public
    class function ValidarCPF(const ACpf: string): Boolean; static;
    class function ValidarCNPJ(const ACnpj: string): Boolean; static;
  end;

implementation

uses
  Util.Texto;

class function TDocumentoUtil.ValidarCPF(const ACpf: string): Boolean;
var
  Cpf: string;
  I, Soma, Resto, Dig1, Dig2: Integer;
  TodosIguais: Boolean;
begin
  Cpf := TTextoUtil.ApenasDigitos(ACpf);
  if Length(Cpf) <> 11 then
    Exit(False);

  // Sequências repetidas (111.111.111-11) passam no cálculo dos DVs, mas são inválidas.
  TodosIguais := True;
  for I := 2 to 11 do
    if Cpf[I] <> Cpf[1] then
    begin
      TodosIguais := False;
      Break;
    end;
  if TodosIguais then
    Exit(False);

  Soma := 0;
  for I := 1 to 9 do
    Soma := Soma + (Ord(Cpf[I]) - Ord('0')) * (11 - I);
  Resto := Soma mod 11;
  if Resto < 2 then
    Dig1 := 0
  else
    Dig1 := 11 - Resto;
  if Dig1 <> (Ord(Cpf[10]) - Ord('0')) then
    Exit(False);

  Soma := 0;
  for I := 1 to 10 do
    Soma := Soma + (Ord(Cpf[I]) - Ord('0')) * (12 - I);
  Resto := Soma mod 11;
  if Resto < 2 then
    Dig2 := 0
  else
    Dig2 := 11 - Resto;
  Result := Dig2 = (Ord(Cpf[11]) - Ord('0'));
end;

class function TDocumentoUtil.ValidarCNPJ(const ACnpj: string): Boolean;
const
  Pesos1: array[1..12] of Integer = (5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
  Pesos2: array[1..13] of Integer = (6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
var
  Cnpj: string;
  I, Soma, Resto, Dig1, Dig2: Integer;
  TodosIguais: Boolean;
begin
  Cnpj := TTextoUtil.ApenasDigitos(ACnpj);
  if Length(Cnpj) <> 14 then
    Exit(False);

  // Mesma regra do CPF: sequência repetida é inválida.
  TodosIguais := True;
  for I := 2 to 14 do
    if Cnpj[I] <> Cnpj[1] then
    begin
      TodosIguais := False;
      Break;
    end;
  if TodosIguais then
    Exit(False);

  Soma := 0;
  for I := 1 to 12 do
    Soma := Soma + (Ord(Cnpj[I]) - Ord('0')) * Pesos1[I];
  Resto := Soma mod 11;
  if Resto < 2 then
    Dig1 := 0
  else
    Dig1 := 11 - Resto;
  if Dig1 <> (Ord(Cnpj[13]) - Ord('0')) then
    Exit(False);

  Soma := 0;
  for I := 1 to 13 do
    Soma := Soma + (Ord(Cnpj[I]) - Ord('0')) * Pesos2[I];
  Resto := Soma mod 11;
  if Resto < 2 then
    Dig2 := 0
  else
    Dig2 := 11 - Resto;
  Result := Dig2 = (Ord(Cnpj[14]) - Ord('0'));
end;

end.
