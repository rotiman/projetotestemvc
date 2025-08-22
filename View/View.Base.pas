unit View.Base;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  Vcl.Grids, Vcl.DBGrids, Data.DB, Vcl.Buttons, Vcl.Mask;

type
  TfrmBase = class(TForm)
    pnlTop: TPanel;
    pnlButtons: TPanel;
    btnIncluir: TBitBtn;
    btnAlterar: TBitBtn;
    btnExcluir: TBitBtn;
    btnPesquisar: TBitBtn;
    btnSair: TBitBtn;
    PageControl: TPageControl;
    tsConsulta: TTabSheet;
    tsCadastro: TTabSheet;
    pnlPesquisa: TPanel;
    lblPesquisar: TLabel;
    edtPesquisaCodigo: TEdit;
    btnPesquisarCodigo: TBitBtn;
    edtPesquisaDescricao: TEdit;
    btnPesquisarDescricao: TBitBtn;
    DBGrid: TDBGrid;
    pnlCadastro: TPanel;
    btnSalvar: TBitBtn;
    btnCancelar: TBitBtn;
    lblCodigo: TLabel;
    edtCodigo: TEdit;
    procedure btnIncluirClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure btnSairClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure btnPesquisarCodigoClick(Sender: TObject);
    procedure btnPesquisarDescricaoClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure DBGridDblClick(Sender: TObject);
    procedure PageControlChange(Sender: TObject);
  private
    FModoEdicao: Boolean;
    FRegistroSelecionado: Integer;
    
    procedure ConfigurarInterface;
    procedure HabilitarControles(const AHabilitar: Boolean);
    procedure LimparCampos;
    procedure ConfigurarBotoes;
  protected
    procedure CarregarDados; virtual; abstract;
    procedure NovoRegistro; virtual; abstract;
    procedure EditarRegistro; virtual; abstract;
    procedure ExcluirRegistro; virtual; abstract;
    procedure SalvarRegistro; virtual; abstract;
    procedure CancelarEdicao; virtual; abstract;
    procedure PesquisarPorCodigo(const ACodigo: string); virtual; abstract;
    procedure PesquisarPorDescricao(const ADescricao: string); virtual; abstract;
    procedure PreencherCampos; virtual; abstract;
    function ValidarCampos: Boolean; virtual; abstract;
    property ModoEdicao: Boolean read FModoEdicao write FModoEdicao;
    property RegistroSelecionado: Integer read FRegistroSelecionado write FRegistroSelecionado;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property CodigoSelecionado: Integer read FRegistroSelecionado;
  end;

implementation

{$R *.dfm}

{ TfrmBase }

constructor TfrmBase.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FModoEdicao := False;
  FRegistroSelecionado := 0;
end;

destructor TfrmBase.Destroy;
begin
  inherited Destroy;
end;

procedure TfrmBase.btnAlterarClick(Sender: TObject);
begin
  try
    if FRegistroSelecionado <= 0 then
    begin
      MessageDlg('Selecione um registro para alterar', mtWarning, [mbOK], 0);
      Exit;
    end;

    FModoEdicao := True;
    EditarRegistro;
    PageControl.ActivePage := tsCadastro;
    ConfigurarBotoes;
  except
    on E: Exception do
      MessageDlg('Erro ao alterar registro: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmBase.btnCancelarClick(Sender: TObject);
begin
  try
    if FModoEdicao then
    begin
      if MessageDlg('Deseja cancelar as alterações?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      begin
        CancelarEdicao;
        FModoEdicao := False;
        PageControl.ActivePage := tsConsulta;
        ConfigurarBotoes;
      end;
    end
    else
    begin
      PageControl.ActivePage := tsConsulta;
      ConfigurarBotoes;
    end;
  except
    on E: Exception do
      MessageDlg('Erro ao cancelar: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmBase.btnExcluirClick(Sender: TObject);
begin
  try
    if FRegistroSelecionado <= 0 then
    begin
      MessageDlg('Selecione um registro para excluir', mtWarning, [mbOK], 0);
      Exit;
    end;

    ExcluirRegistro;
    CarregarDados;
  except
    on E: Exception do
      MessageDlg('Erro ao excluir registro: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmBase.btnIncluirClick(Sender: TObject);
begin
  try
    FModoEdicao := True;
    FRegistroSelecionado := 0;
    NovoRegistro;
    PageControl.ActivePage := tsCadastro;
    ConfigurarBotoes;
  except
    on E: Exception do
      MessageDlg('Erro ao incluir registro: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmBase.btnPesquisarClick(Sender: TObject);
begin
  try
    CarregarDados;
  except
    on E: Exception do
      MessageDlg('Erro ao pesquisar: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmBase.btnPesquisarCodigoClick(Sender: TObject);
begin
  try
    if Trim(edtPesquisaCodigo.Text) <> '' then
      PesquisarPorCodigo(edtPesquisaCodigo.Text)
    else
      MessageDlg('Informe o código para pesquisa', mtWarning, [mbOK], 0);
  except
    on E: Exception do
      MessageDlg('Erro ao pesquisar por código: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmBase.btnPesquisarDescricaoClick(Sender: TObject);
begin
  try
    if Trim(edtPesquisaDescricao.Text) <> '' then
      PesquisarPorDescricao(edtPesquisaDescricao.Text)
    else
      MessageDlg('Informe a descrição para pesquisa', mtWarning, [mbOK], 0);
  except
    on E: Exception do
      MessageDlg('Erro ao pesquisar por descrição: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmBase.btnSairClick(Sender: TObject);
begin
  if FModoEdicao then
  begin
    if MessageDlg('Existem alterações não salvas. Deseja sair mesmo assim?', mtConfirmation, [mbYes, mbNo], 0) = mrNo then
      Exit;
  end;

  Close;
end;

procedure TfrmBase.btnSalvarClick(Sender: TObject);
begin
  try
    if not ValidarCampos then
      Exit;

    SalvarRegistro;
    FModoEdicao := False;
    PageControl.ActivePage := tsConsulta;
    CarregarDados;
    ConfigurarBotoes;
  except
    on E: Exception do
      MessageDlg('Erro ao salvar registro: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmBase.ConfigurarBotoes;
begin
  if PageControl.ActivePage = tsCadastro then
  begin
    btnIncluir.Enabled := False;
    btnAlterar.Enabled := False;
    btnExcluir.Enabled := False;
    btnPesquisar.Enabled := False;
    btnSalvar.Enabled := True;
    btnCancelar.Enabled := True;

    HabilitarControles(True);
  end
  else
  begin
    btnIncluir.Enabled := True;
    btnAlterar.Enabled := (FRegistroSelecionado > 0);
    btnExcluir.Enabled := (FRegistroSelecionado > 0);
    btnPesquisar.Enabled := True;
    btnSalvar.Enabled := False;
    btnCancelar.Enabled := False;

    HabilitarControles(False);
  end;
end;

procedure TfrmBase.ConfigurarInterface;
begin
  Caption := 'Cadastro Base';
  Position := poScreenCenter;
  WindowState := wsNormal;
  PageControl.ActivePage := tsConsulta;
  ConfigurarBotoes;
  DBGrid.Options := DBGrid.Options + [dgRowSelect, dgAlwaysShowSelection];
end;

procedure TfrmBase.DBGridDblClick(Sender: TObject);
begin
  if btnAlterar.Enabled then
    btnAlterarClick(Sender);
end;

procedure TfrmBase.FormCreate(Sender: TObject);
begin
  ConfigurarInterface;
end;

procedure TfrmBase.FormShow(Sender: TObject);
begin
  try
    CarregarDados;
    ConfigurarBotoes;
  except
    on E: Exception do
      MessageDlg('Erro ao carregar dados: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TfrmBase.HabilitarControles(const AHabilitar: Boolean);
var
  I: Integer;
begin
  for I := 0 to pnlCadastro.ControlCount - 1 do
  begin
    if (pnlCadastro.Controls[I] is TEdit) and (pnlCadastro.Controls[I] <> edtCodigo) then
      TEdit(pnlCadastro.Controls[I]).Enabled := AHabilitar
    else if pnlCadastro.Controls[I] is TComboBox then
      TComboBox(pnlCadastro.Controls[I]).Enabled := AHabilitar
    else if pnlCadastro.Controls[I] is TMemo then
      TMemo(pnlCadastro.Controls[I]).Enabled := AHabilitar;
  end;
  edtCodigo.Enabled := AHabilitar and (FRegistroSelecionado = 0);
end;

procedure TfrmBase.LimparCampos;
var
  I: Integer;
begin
  for I := 0 to pnlCadastro.ControlCount - 1 do
  begin
    if pnlCadastro.Controls[I] is TEdit then
      TEdit(pnlCadastro.Controls[I]).Clear
    else if pnlCadastro.Controls[I] is TComboBox then
      TComboBox(pnlCadastro.Controls[I]).ItemIndex := -1
    else if pnlCadastro.Controls[I] is TMemo then
      TMemo(pnlCadastro.Controls[I]).Clear;
  end;
end;

procedure TfrmBase.PageControlChange(Sender: TObject);
begin
  ConfigurarBotoes;
  
  if PageControl.ActivePage = tsCadastro then
  begin
    if FModoEdicao and (FRegistroSelecionado > 0) then
      PreencherCampos;
  end;
end;

end.