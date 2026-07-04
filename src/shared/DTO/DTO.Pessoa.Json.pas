unit DTO.Pessoa.Json;

interface

uses
  System.JSON,
  System.Generics.Collections,
  DTO.Pessoa;

type

  TPessoaJson = class
  public
    class function PessoaToJson(const ADto: TPessoaDTO): TJSONObject; static;
    class function PessoaFromJson(const AJson: TJSONObject): TPessoaDTO; static;

    class function PessoaToJsonString(const ADto: TPessoaDTO): string; static;
    class function PessoaFromJsonString(const AJson: string): TPessoaDTO; static;

    class function ListaToJsonString(const ALista: TObjectList<TPessoaDTO>): string; static;
    class function ListaFromJsonString(const AJson: string): TObjectList<TPessoaDTO>; static;
  end;

implementation

uses
  System.SysUtils,
  Util.Json;

class function TPessoaJson.PessoaToJson(const ADto: TPessoaDTO): TJSONObject;
var
  Obj, EndObj, IntObj: TJSONObject;
  Arr: TJSONArray;
  I: Integer;
  Ender: TEnderecoDTO;
begin
  Obj := TJSONObject.Create;
  Obj.AddPair('idPessoa', TJSONNumber.Create(ADto.IdPessoa));
  Obj.AddPair('flNatureza', TJSONNumber.Create(ADto.FlNatureza));
  Obj.AddPair('documento', ADto.Documento);
  Obj.AddPair('primeiroNome', ADto.PrimeiroNome);
  Obj.AddPair('segundoNome', ADto.SegundoNome);
  if ADto.DataRegistro > 0 then
    Obj.AddPair('dataRegistro', TJsonUtil.DataParaIso(ADto.DataRegistro))
  else
    Obj.AddPair('dataRegistro', TJSONNull.Create);

  Arr := TJSONArray.Create;
  for I := 0 to ADto.Enderecos.Count - 1 do
  begin
    Ender := ADto.Enderecos[I];
    EndObj := TJSONObject.Create;
    EndObj.AddPair('idEndereco', TJSONNumber.Create(Ender.IdEndereco));
    EndObj.AddPair('cep', Ender.Cep);
    if Ender.TemIntegracao then
    begin
      IntObj := TJSONObject.Create;
      IntObj.AddPair('uf', Ender.Integracao.Uf);
      IntObj.AddPair('cidade', Ender.Integracao.Cidade);
      IntObj.AddPair('bairro', Ender.Integracao.Bairro);
      IntObj.AddPair('logradouro', Ender.Integracao.Logradouro);
      IntObj.AddPair('complemento', Ender.Integracao.Complemento);
      EndObj.AddPair('integracao', IntObj);
    end;
    Arr.AddElement(EndObj);
  end;
  Obj.AddPair('enderecos', Arr);
  Result := Obj;
end;

class function TPessoaJson.PessoaFromJson(const AJson: TJSONObject): TPessoaDTO;
var
  Dto: TPessoaDTO;
  Arr: TJSONArray;
  I: Integer;
  EndVal, IntVal: TJSONValue;
  EndObj: TJSONObject;
  EndDto: TEnderecoDTO;
begin
  Dto := TPessoaDTO.Create;
  try
    Dto.IdPessoa := TJsonUtil.LerInt64(AJson, 'idPessoa');
    Dto.FlNatureza := TJsonUtil.LerInt(AJson, 'flNatureza');
    Dto.Documento := TJsonUtil.LerString(AJson, 'documento');
    Dto.PrimeiroNome := TJsonUtil.LerString(AJson, 'primeiroNome');
    Dto.SegundoNome := TJsonUtil.LerString(AJson, 'segundoNome');
    Dto.DataRegistro := TJsonUtil.IsoParaData(TJsonUtil.LerString(AJson, 'dataRegistro'));

    EndVal := AJson.GetValue('enderecos');
    if EndVal is TJSONArray then
    begin
      Arr := TJSONArray(EndVal);
      for I := 0 to Arr.Count - 1 do
      begin
        if not (Arr.Items[I] is TJSONObject) then
          Continue;
        EndObj := TJSONObject(Arr.Items[I]);
        EndDto := Dto.AddEndereco;
        EndDto.IdEndereco := TJsonUtil.LerInt64(EndObj, 'idEndereco');
        EndDto.Cep := TJsonUtil.LerString(EndObj, 'cep');
        IntVal := EndObj.GetValue('integracao');
        if IntVal is TJSONObject then
        begin
          EndDto.Integracao.Uf := TJsonUtil.LerString(TJSONObject(IntVal), 'uf');
          EndDto.Integracao.Cidade := TJsonUtil.LerString(TJSONObject(IntVal), 'cidade');
          EndDto.Integracao.Bairro := TJsonUtil.LerString(TJSONObject(IntVal), 'bairro');
          EndDto.Integracao.Logradouro := TJsonUtil.LerString(TJSONObject(IntVal), 'logradouro');
          EndDto.Integracao.Complemento := TJsonUtil.LerString(TJSONObject(IntVal), 'complemento');
        end;
      end;
    end;
    Result := Dto;
  except
    Dto.Free;
    raise;
  end;
end;

class function TPessoaJson.PessoaToJsonString(const ADto: TPessoaDTO): string;
var
  Obj: TJSONObject;
begin
  Obj := PessoaToJson(ADto);
  try
    Result := Obj.ToJSON;
  finally
    Obj.Free;
  end;
end;

class function TPessoaJson.PessoaFromJsonString(const AJson: string): TPessoaDTO;
var
  V: TJSONValue;
begin
  V := TJSONObject.ParseJSONValue(AJson);
  try
    if not (V is TJSONObject) then
      raise EArgumentException.Create('JSON de pessoa inválido.');
    Result := PessoaFromJson(TJSONObject(V));
  finally
    V.Free;
  end;
end;

class function TPessoaJson.ListaToJsonString(const ALista: TObjectList<TPessoaDTO>): string;
var
  Arr: TJSONArray;
  I: Integer;
begin
  Arr := TJSONArray.Create;
  try
    for I := 0 to ALista.Count - 1 do
      Arr.AddElement(PessoaToJson(ALista[I]));
    Result := Arr.ToJSON;
  finally
    Arr.Free;
  end;
end;

class function TPessoaJson.ListaFromJsonString(const AJson: string): TObjectList<TPessoaDTO>;
var
  V: TJSONValue;
  Arr: TJSONArray;
  I: Integer;
  Lista: TObjectList<TPessoaDTO>;
begin
  Lista := TObjectList<TPessoaDTO>.Create(True);
  try
    V := TJSONObject.ParseJSONValue(AJson);
    try
      if not (V is TJSONArray) then
        raise EArgumentException.Create('JSON de lista de pessoas inválido.');
      Arr := TJSONArray(V);
      for I := 0 to Arr.Count - 1 do
        if Arr.Items[I] is TJSONObject then
          Lista.Add(PessoaFromJson(TJSONObject(Arr.Items[I])));
    finally
      V.Free;
    end;
    Result := Lista;
  except
    Lista.Free;
    raise;
  end;
end;

end.
