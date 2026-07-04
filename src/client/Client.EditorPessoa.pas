unit Client.EditorPessoa;

interface

uses
  System.SysUtils,
  System.Classes,
  System.UITypes,
  Vcl.Forms,
  Vcl.Controls,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Mask,
  DTO.Pessoa;

type

  TSalvarPessoaProc = reference to procedure(const ADto: TPessoaDTO);

  TFormEditorPessoa = class(TForm)
    PainelTitulo: TPanel;
    LblTitulo: TLabel;
    LblNatureza: TLabel;
    LblDocumento: TLabel;
    LblPrimeiro: TLabel;
    LblSegundo: TLabel;
    LblCep: TLabel;
    LblDica: TLabel;
    LblErro: TLabel;
    CbNatureza: TComboBox;
    EdDocumento: TMaskEdit;
    EdPrimeiro: TEdit;
    EdSegundo: TEdit;
    EdCep: TMaskEdit;
    GbEndereco: TGroupBox;
    LblLogradouro: TLabel;
    LblBairro: TLabel;
    LblCidade: TLabel;
    LblUf: TLabel;
    LblComplemento: TLabel;
    EdLogradouro: TEdit;
    EdBairro: TEdit;
    EdCidade: TEdit;
    EdUf: TEdit;
    EdComplemento: TEdit;
    BtnSalvar: TButton;
    BtnCancelar: TButton;
    procedure FormCreate(Sender: TObject);
    procedure CbNaturezaChange(Sender: TObject);
    procedure EdCepChange(Sender: TObject);
    procedure BtnSalvarClick(Sender: TObject);
  private
    FDto: TPessoaDTO;
    FSalvar: TSalvarPessoaProc;
    procedure AtualizarRotulos;
    procedure MostrarErro(const AMensagem: string);
    function ValidarCampos(out AErro: string): Boolean;
    procedure PreencherEndereco(const ALogradouro, ABairro, ACidade, AUf,
      AComplemento: string);
    procedure LimparEndereco;
    procedure CarregarDto(const ADto: TPessoaDTO);
    procedure AplicarNoDto(const ADto: TPessoaDTO);
  public
    class function Editar(const ADto: TPessoaDTO;
      const ASalvar: TSalvarPessoaProc): Boolean; static;
  end;

implementation

{$R *.dfm}

uses
  Client.Tema,
  Util.Texto,
  Util.Documento;

const

  // Máscaras com 9 (dígito opcional): com 0 a VCL valida sozinha no OnExit e dispara
  // o erro genérico "Invalid input value" em campo incompleto ou vazio. A completude
  // é checada em ValidarCampos com mensagem específica; ";0" devolve só dígitos no Text.
  MASCARA_CPF  = '999.999.999-99;0;_';
  MASCARA_CNPJ = '99.999.999/9999-99;0;_';

procedure TFormEditorPessoa.FormCreate(Sender: TObject);
begin
  PainelTitulo.Color := COR_CABECALHO;
  LblErro.Font.Color := COR_ERRO;
  EdLogradouro.Color := COR_CAMPO_LEITURA;
  EdBairro.Color := COR_CAMPO_LEITURA;
  EdCidade.Color := COR_CAMPO_LEITURA;
  EdUf.Color := COR_CAMPO_LEITURA;
  EdComplemento.Color := COR_CAMPO_LEITURA;

  // Textos acentuados ficam no fonte (UTF-8 com BOM); o .dfm é mantido ASCII.
  GbEndereco.Caption := ' Endereço (ViaCEP) ';
  LblDica.Caption := 'Somente leitura: preenchido pela integração ViaCEP do '
    + 'servidor (botão "Atualizar CEPs" na tela principal).';

  CbNatureza.Items.Add('Física (CPF)');
  CbNatureza.Items.Add('Jurídica (CNPJ)');
  CbNatureza.ItemIndex := 0;
  AtualizarRotulos;
end;

procedure TFormEditorPessoa.CbNaturezaChange(Sender: TObject);
begin
  AtualizarRotulos;
end;

procedure TFormEditorPessoa.AtualizarRotulos;
var
  Digitos: string;
begin

  // Trocar EditMask reformata o campo; os dígitos digitados são preservados e reaplicados.
  Digitos := TTextoUtil.ApenasDigitos(EdDocumento.Text);
  if CbNatureza.ItemIndex = 1 then
  begin
    LblDocumento.Caption := 'CNPJ:';
    LblPrimeiro.Caption := 'Razão social:';
    LblSegundo.Caption := 'Nome fantasia:';
    EdDocumento.EditMask := MASCARA_CNPJ;
  end
  else
  begin
    LblDocumento.Caption := 'CPF:';
    LblPrimeiro.Caption := 'Primeiro nome:';
    LblSegundo.Caption := 'Sobrenome:';
    EdDocumento.EditMask := MASCARA_CPF;
  end;
  EdDocumento.Text := Digitos;
end;

procedure TFormEditorPessoa.MostrarErro(const AMensagem: string);
begin
  LblErro.Caption := AMensagem;
  LblErro.Visible := AMensagem <> '';
end;

procedure TFormEditorPessoa.PreencherEndereco(const ALogradouro, ABairro,
  ACidade, AUf, AComplemento: string);
begin
  EdLogradouro.Text := ALogradouro;
  EdBairro.Text := ABairro;
  EdCidade.Text := ACidade;
  EdUf.Text := AUf;
  EdComplemento.Text := AComplemento;
end;

procedure TFormEditorPessoa.LimparEndereco;
begin
  PreencherEndereco('', '', '', '', '');
end;

procedure TFormEditorPessoa.EdCepChange(Sender: TObject);
begin

  LimparEndereco;
end;

function TFormEditorPessoa.ValidarCampos(out AErro: string): Boolean;
var
  DocDigitos, CepDigitos: string;
begin
  AErro := '';
  DocDigitos := TTextoUtil.ApenasDigitos(EdDocumento.Text);
  if CbNatureza.ItemIndex = 1 then
  begin
    if Trim(EdPrimeiro.Text) = '' then
      AErro := 'Informe a razão social.'
    else if Trim(EdSegundo.Text) = '' then
      AErro := 'Informe o nome fantasia.'
    else if DocDigitos = '' then
      AErro := 'Informe o CNPJ.'
    else if Length(DocDigitos) <> 14 then
      AErro := 'CNPJ incompleto: informe os 14 dígitos ('
        + IntToStr(Length(DocDigitos)) + ' digitados).'
    else if not TDocumentoUtil.ValidarCNPJ(DocDigitos) then
      AErro := 'CNPJ inválido. Confira os dígitos verificadores.';
  end
  else
  begin
    if Trim(EdPrimeiro.Text) = '' then
      AErro := 'Informe o primeiro nome.'
    else if Trim(EdSegundo.Text) = '' then
      AErro := 'Informe o sobrenome.'
    else if DocDigitos = '' then
      AErro := 'Informe o CPF.'
    else if Length(DocDigitos) <> 11 then
      AErro := 'CPF incompleto: informe os 11 dígitos ('
        + IntToStr(Length(DocDigitos)) + ' digitados).'
    else if not TDocumentoUtil.ValidarCPF(DocDigitos) then
      AErro := 'CPF inválido. Confira os dígitos verificadores.';
  end;

  if AErro = '' then
  begin

    CepDigitos := TTextoUtil.ApenasDigitos(EdCep.Text);
    if (CepDigitos <> '') and (Length(CepDigitos) <> 8) then
      AErro := 'CEP incompleto: informe os 8 dígitos ('
        + IntToStr(Length(CepDigitos)) + ' digitados) ou deixe em branco.';
  end;

  Result := AErro = '';
end;

procedure TFormEditorPessoa.BtnSalvarClick(Sender: TObject);
var
  Erro: string;
begin
  MostrarErro('');

  if not ValidarCampos(Erro) then
  begin
    MostrarErro(Erro);
    Exit;
  end;

  AplicarNoDto(FDto);
  try
    FSalvar(FDto);
    ModalResult := mrOk; // fecha somente após a API confirmar
  except
    on E: Exception do
      MostrarErro(E.Message);
  end;
end;

procedure TFormEditorPessoa.CarregarDto(const ADto: TPessoaDTO);
var
  Endereco: TEnderecoDTO;
begin
  if ADto.FlNatureza = 2 then
    CbNatureza.ItemIndex := 1
  else
    CbNatureza.ItemIndex := 0;
  AtualizarRotulos;
  EdDocumento.Text := TTextoUtil.ApenasDigitos(ADto.Documento);
  EdPrimeiro.Text := ADto.PrimeiroNome;
  EdSegundo.Text := ADto.SegundoNome;

  if ADto.Enderecos.Count > 0 then
  begin
    Endereco := ADto.Enderecos[0];
    EdCep.Text := TTextoUtil.ApenasDigitos(Endereco.Cep);
    if Endereco.TemIntegracao then
      PreencherEndereco(Endereco.Integracao.Logradouro,
        Endereco.Integracao.Bairro, Endereco.Integracao.Cidade,
        Endereco.Integracao.Uf, Endereco.Integracao.Complemento);
  end;
end;

procedure TFormEditorPessoa.AplicarNoDto(const ADto: TPessoaDTO);
begin
  if CbNatureza.ItemIndex = 1 then
    ADto.FlNatureza := 2
  else
    ADto.FlNatureza := 1;
  ADto.Documento := TTextoUtil.ApenasDigitos(EdDocumento.Text);
  ADto.PrimeiroNome := EdPrimeiro.Text;
  ADto.SegundoNome := EdSegundo.Text;
  if ADto.Enderecos.Count = 0 then
    ADto.AddEndereco;
  ADto.Enderecos[0].Cep := TTextoUtil.ApenasDigitos(EdCep.Text);
  // dtregistro não é enviado: o servidor atribui a data do cadastro.

end;

class function TFormEditorPessoa.Editar(const ADto: TPessoaDTO;
  const ASalvar: TSalvarPessoaProc): Boolean;
var
  Form: TFormEditorPessoa;
begin
  Form := TFormEditorPessoa.Create(nil);
  try
    Form.FDto := ADto;
    Form.FSalvar := ASalvar;
    Form.CarregarDto(ADto);
    Result := Form.ShowModal = mrOk;
  finally
    Form.Free;
  end;
end;

end.
