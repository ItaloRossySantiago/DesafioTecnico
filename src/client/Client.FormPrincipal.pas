unit Client.FormPrincipal;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Grids,
  DTO.Pessoa,
  Client.ApiPessoa;

type

  TFormPrincipal = class(TForm)
    PainelCabecalho: TPanel;
    LblTitulo: TLabel;
    LblSubtitulo: TLabel;
    PainelBotoes: TPanel;
    BtnAtualizar: TButton;
    BtnNovo: TButton;
    BtnEditar: TButton;
    BtnExcluir: TButton;
    BtnLote: TButton;
    BtnCeps: TButton;
    GradePessoas: TStringGrid;
    MemoLog: TMemo;
    procedure FormCreate(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure GradePessoasDrawCell(Sender: TObject; ACol, ARow: Integer;
      Rect: TRect; State: TGridDrawState);
    procedure BtnAtualizarClick(Sender: TObject);
    procedure BtnNovoClick(Sender: TObject);
    procedure BtnEditarClick(Sender: TObject);
    procedure BtnExcluirClick(Sender: TObject);
    procedure BtnLoteClick(Sender: TObject);
    procedure BtnCepsClick(Sender: TObject);
  private
    FApi: IPessoaApiClient;
    FIds: TArray<Int64>;
    FOperacoesPendentes: Integer;
    procedure AplicarTema;
    procedure ConfigurarCabecalhoGrade;
    procedure CarregarLista;
    procedure PreencherGrade(const ALista: TObjectList<TPessoaDTO>);
    procedure Log(const AMensagem: string);
    function IdSelecionado: Int64;
    procedure ExecutarEmThread(const AProc: TProc);
  end;

var
  FormPrincipal: TFormPrincipal;

implementation

{$R *.dfm}

uses
  System.UITypes,
  Client.Tema,
  Client.GeradorDados,
  Client.EditorPessoa;

function NaturezaTexto(const AFl: SmallInt): string;
begin
  if AFl = 2 then
    Result := 'Jurídica'
  else
    Result := 'Física';
end;

procedure TFormPrincipal.FormCreate(Sender: TObject);
begin
  FApi := TPessoaApiClient.Create('http://localhost:9000');
  AplicarTema;
  ConfigurarCabecalhoGrade;
  Log('Cliente iniciado. Servidor esperado em http://localhost:9000');
  CarregarLista;
end;

procedure TFormPrincipal.AplicarTema;
begin
  PainelCabecalho.Color := COR_CABECALHO;
  LblSubtitulo.Font.Color := COR_SUBTITULO;
  PainelBotoes.Color := COR_TOOLBAR;
  MemoLog.Color := COR_LOG_FUNDO;
  MemoLog.Font.Color := COR_LOG_TEXTO;
  GradePessoas.RowHeights[0] := 30;
end;

procedure TFormPrincipal.ConfigurarCabecalhoGrade;
begin
  GradePessoas.Cells[0, 0] := 'Id';
  GradePessoas.Cells[1, 0] := 'Natureza';
  GradePessoas.Cells[2, 0] := 'Documento';
  GradePessoas.Cells[3, 0] := 'Primeiro nome';
  GradePessoas.Cells[4, 0] := 'Segundo nome';
  GradePessoas.Cells[5, 0] := 'Registro';
  GradePessoas.ColWidths[0] := 70;
  GradePessoas.ColWidths[1] := 90;
  GradePessoas.ColWidths[2] := 180;
  GradePessoas.ColWidths[3] := 220;
  GradePessoas.ColWidths[4] := 220;
  GradePessoas.ColWidths[5] := 110;
end;

procedure TFormPrincipal.GradePessoasDrawCell(Sender: TObject; ACol, ARow: Integer;
  Rect: TRect; State: TGridDrawState);
var
  Texto: string;
  Fundo, CorFonte: TColor;
  AlturaTexto: Integer;
begin
  Texto := GradePessoas.Cells[ACol, ARow];

  if ARow = 0 then
  begin
    Fundo := COR_CABECALHO;
    CorFonte := clWhite;
    GradePessoas.Canvas.Font.Style := [fsBold];
  end
  else
  begin
    GradePessoas.Canvas.Font.Style := [];
    if gdSelected in State then
      Fundo := COR_LINHA_SELECIONADA
    else if Odd(ARow) then
      Fundo := clWhite
    else
      Fundo := COR_ZEBRA;
    CorFonte := COR_TEXTO;
  end;

  GradePessoas.Canvas.Brush.Color := Fundo;
  GradePessoas.Canvas.Font.Color := CorFonte;
  GradePessoas.Canvas.FillRect(Rect);
  AlturaTexto := GradePessoas.Canvas.TextHeight('Ag');
  GradePessoas.Canvas.TextRect(Rect, Rect.Left + 8,
    Rect.Top + ((Rect.Bottom - Rect.Top - AlturaTexto) div 2), Texto);
end;

procedure TFormPrincipal.CarregarLista;
begin

  ExecutarEmThread(
    procedure
    var
      Lista: TObjectList<TPessoaDTO>;
    begin
      // Busca em thread; o preenchimento volta à UI thread, que assume e libera a lista.
      Lista := FApi.Listar;
      TThread.Queue(nil,
        procedure
        begin
          try
            PreencherGrade(Lista);
          finally
            Lista.Free;
          end;
        end);
    end);
end;

procedure TFormPrincipal.PreencherGrade(const ALista: TObjectList<TPessoaDTO>);
var
  I: Integer;
  Dto: TPessoaDTO;
begin
  SetLength(FIds, ALista.Count);
  if ALista.Count = 0 then
  begin
    GradePessoas.RowCount := 2;
    for I := 0 to GradePessoas.ColCount - 1 do
      GradePessoas.Cells[I, 1] := '';
    Log('Nenhuma pessoa cadastrada.');
    Exit;
  end;

  GradePessoas.RowCount := ALista.Count + 1;
  for I := 0 to ALista.Count - 1 do
  begin
    Dto := ALista[I];
    FIds[I] := Dto.IdPessoa;
    GradePessoas.Cells[0, I + 1] := IntToStr(Dto.IdPessoa);
    GradePessoas.Cells[1, I + 1] := NaturezaTexto(Dto.FlNatureza);
    GradePessoas.Cells[2, I + 1] := Dto.Documento;
    GradePessoas.Cells[3, I + 1] := Dto.PrimeiroNome;
    GradePessoas.Cells[4, I + 1] := Dto.SegundoNome;
    if Dto.DataRegistro > 0 then
      GradePessoas.Cells[5, I + 1] := DateToStr(Dto.DataRegistro)
    else
      GradePessoas.Cells[5, I + 1] := '';
  end;
  Log(Format('%d pessoa(s) na lista.', [ALista.Count]));
end;

function TFormPrincipal.IdSelecionado: Int64;
var
  Indice: Integer;
begin
  Result := 0;
  Indice := GradePessoas.Row - 1;
  if (Indice >= 0) and (Indice <= High(FIds)) then
    Result := FIds[Indice];
end;

procedure TFormPrincipal.Log(const AMensagem: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + AMensagem);
end;

procedure TFormPrincipal.ExecutarEmThread(const AProc: TProc);
begin

  Inc(FOperacoesPendentes);
  PainelBotoes.Enabled := False;
  TThread.CreateAnonymousThread(
    procedure
    var
      Erro: string;
    begin
      Erro := '';
      try
        AProc();
      except
        on E: Exception do
          Erro := E.Message;
      end;
      TThread.Queue(nil,
        procedure
        begin
          Dec(FOperacoesPendentes);
          PainelBotoes.Enabled := True;
          if Erro <> '' then
            Log('Erro: ' + Erro);
        end);
    end).Start;
end;

// Com operação pendente o form não fecha: um TThread.Queue pendente não pode tocar controles destruídos.
procedure TFormPrincipal.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := FOperacoesPendentes = 0;
  if not CanClose then
    Log('Aguarde a operação em andamento terminar antes de fechar.');
end;

procedure TFormPrincipal.BtnAtualizarClick(Sender: TObject);
begin
  Log('Atualizando lista...');
  CarregarLista;
end;

procedure TFormPrincipal.BtnNovoClick(Sender: TObject);
var
  Dto: TPessoaDTO;
  NovoId: Int64;
begin
  Dto := TPessoaDTO.Create;
  try
    Dto.FlNatureza := 1;
    NovoId := 0;
    if TFormEditorPessoa.Editar(Dto,
      procedure(const APessoa: TPessoaDTO)
      begin
        NovoId := FApi.Inserir(APessoa);
      end) then
    begin
      Log(Format('Pessoa criada com id %d.', [NovoId]));
      CarregarLista;
    end;
  finally
    Dto.Free;
  end;
end;

procedure TFormPrincipal.BtnEditarClick(Sender: TObject);
var
  Id: Int64;
  Dto: TPessoaDTO;
begin
  Id := IdSelecionado;
  if Id <= 0 then
  begin
    Log('Selecione uma pessoa na grade.');
    Exit;
  end;
  Dto := FApi.ObterPorId(Id);
  try
    if TFormEditorPessoa.Editar(Dto,
      procedure(const APessoa: TPessoaDTO)
      begin
        FApi.Atualizar(Id, APessoa);
      end) then
    begin
      Log(Format('Pessoa %d atualizada.', [Id]));
      CarregarLista;
    end;
  finally
    Dto.Free;
  end;
end;

procedure TFormPrincipal.BtnExcluirClick(Sender: TObject);
var
  Id: Int64;
begin
  Id := IdSelecionado;
  if Id <= 0 then
  begin
    Log('Selecione uma pessoa na grade.');
    Exit;
  end;
  if MessageDlg(Format('Excluir a pessoa %d?', [Id]), mtConfirmation,
    [mbYes, mbNo], 0) = mrYes then
  begin
    FApi.Excluir(Id);
    Log(Format('Pessoa %d removida.', [Id]));
    CarregarLista;
  end;
end;

procedure TFormPrincipal.BtnLoteClick(Sender: TObject);
var
  Texto: string;
  Quantidade: Integer;
begin
  Texto := '50000';
  if not InputQuery('Inserir lote', 'Quantidade de pessoas a gerar:', Texto) then
    Exit;
  Quantidade := StrToIntDef(Texto, 0);
  if Quantidade <= 0 then
  begin
    Log('Quantidade inválida.');
    Exit;
  end;

  Log(Format('Gerando %d pessoas e enviando em lote...', [Quantidade]));
  ExecutarEmThread(
    procedure
    var
      Lista: TObjectList<TPessoaDTO>;
      Resumo: TResumoLote;
      Inicio: TDateTime;
    begin
      Lista := TGeradorPessoas.GerarLista(Quantidade);
      try
        Inicio := Now;
        Resumo := FApi.InserirLote(Lista);
        TThread.Queue(nil,
          procedure
          begin
            Log(Format('Lote: %d inserido(s), %d duplicado(s) ignorado(s), em %.2f s.',
              [Resumo.Inseridos, Resumo.Duplicados, (Now - Inicio) * 86400]));
            CarregarLista;
          end);
      finally
        Lista.Free;
      end;
    end);
end;

procedure TFormPrincipal.BtnCepsClick(Sender: TObject);
begin
  Log('Disparando integração ViaCEP (threads no servidor)...');
  ExecutarEmThread(
    procedure
    var
      Resumo: TResumoIntegracao;
    begin
      Resumo := FApi.AtualizarCeps;
      TThread.Queue(nil,
        procedure
        begin
          Log(Format('Integração: processados=%d, sucesso=%d, falha=%d.',
            [Resumo.Processados, Resumo.Sucesso, Resumo.Falha]));
          CarregarLista;
        end);
    end);
end;

end.
