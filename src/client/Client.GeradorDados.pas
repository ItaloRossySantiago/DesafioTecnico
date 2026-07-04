unit Client.GeradorDados;

interface

uses
  System.Generics.Collections,
  DTO.Pessoa;

type

  TGeradorPessoas = class
  public
    class function GerarCPF: string; static;
    class function GerarCNPJ: string; static;
    class function GerarUma: TPessoaDTO; static;
    class function GerarLista(const AQtd: Integer): TObjectList<TPessoaDTO>; static;
  end;

implementation

uses
  System.SysUtils;

const
  CEPS: array[0..7] of string = (
    '01001000', '20040002', '30140071', '40020000',
    '70040902', '80010000', '90010150', '60160230');

class function TGeradorPessoas.GerarCPF: string;
var
  Dig: array[0..10] of Integer;
  I, Soma, Resto: Integer;
  Texto: string;
  TodosIguais: Boolean;
begin
  for I := 0 to 8 do
    Dig[I] := Random(10);

  TodosIguais := True;
  for I := 1 to 8 do
    if Dig[I] <> Dig[0] then
    begin
      TodosIguais := False;
      Break;
    end;
  if TodosIguais then
    Dig[8] := (Dig[8] + 1) mod 10;

  Soma := 0;
  for I := 0 to 8 do
    Soma := Soma + Dig[I] * (10 - I);
  Resto := Soma mod 11;
  if Resto < 2 then Dig[9] := 0 else Dig[9] := 11 - Resto;

  Soma := 0;
  for I := 0 to 9 do
    Soma := Soma + Dig[I] * (11 - I);
  Resto := Soma mod 11;
  if Resto < 2 then Dig[10] := 0 else Dig[10] := 11 - Resto;

  Texto := '';
  for I := 0 to 10 do
    Texto := Texto + IntToStr(Dig[I]);
  Result := Texto;
end;

class function TGeradorPessoas.GerarCNPJ: string;
const
  P1: array[0..11] of Integer = (5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
  P2: array[0..12] of Integer = (6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
var
  Dig: array[0..13] of Integer;
  I, Soma, Resto: Integer;
  Texto: string;
begin
  for I := 0 to 7 do
    Dig[I] := Random(10);

  Dig[8] := 0; Dig[9] := 0; Dig[10] := 0; Dig[11] := 1;

  Soma := 0;
  for I := 0 to 11 do
    Soma := Soma + Dig[I] * P1[I];
  Resto := Soma mod 11;
  if Resto < 2 then Dig[12] := 0 else Dig[12] := 11 - Resto;

  Soma := 0;
  for I := 0 to 12 do
    Soma := Soma + Dig[I] * P2[I];
  Resto := Soma mod 11;
  if Resto < 2 then Dig[13] := 0 else Dig[13] := 11 - Resto;

  Texto := '';
  for I := 0 to 13 do
    Texto := Texto + IntToStr(Dig[I]);
  Result := Texto;
end;

class function TGeradorPessoas.GerarUma: TPessoaDTO;
var
  Dto: TPessoaDTO;
  Endereco: TEnderecoDTO;
  Fisica: Boolean;
  Sufixo: Integer;
begin
  Dto := TPessoaDTO.Create;
  try
    Fisica := Random(2) = 0;
    Sufixo := Random(1000000);
    if Fisica then
    begin
      Dto.FlNatureza := 1;
      Dto.Documento := GerarCPF;
      Dto.PrimeiroNome := 'Nome' + IntToStr(Sufixo);
      Dto.SegundoNome := 'Sobrenome' + IntToStr(Sufixo);
    end
    else
    begin
      Dto.FlNatureza := 2;
      Dto.Documento := GerarCNPJ;
      Dto.PrimeiroNome := 'Empresa ' + IntToStr(Sufixo) + ' LTDA';
      Dto.SegundoNome := 'Fantasia ' + IntToStr(Sufixo);
    end;
    Dto.DataRegistro := Date;

    Endereco := Dto.AddEndereco;
    Endereco.Cep := CEPS[Random(Length(CEPS))];

    Result := Dto;
  except
    Dto.Free;
    raise;
  end;
end;

class function TGeradorPessoas.GerarLista(const AQtd: Integer): TObjectList<TPessoaDTO>;
var
  Lista: TObjectList<TPessoaDTO>;
  I: Integer;
begin
  Lista := TObjectList<TPessoaDTO>.Create(True);
  try
    for I := 1 to AQtd do
      Lista.Add(GerarUma);
    Result := Lista;
  except
    Lista.Free;
    raise;
  end;
end;

initialization
  Randomize;

end.
