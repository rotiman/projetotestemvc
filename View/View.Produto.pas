unit View.Produto;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, View.Base, Vcl.ComCtrls, Vcl.Grids,
  Vcl.DBGrids, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Buttons, Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param,
  FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf,
  FireDAC.Stan.Async, FireDAC.DApt, FireDAC.Comp.DataSet, FireDAC.Comp.Client,
  Model.Interfaces, Controller.Produto, Model.Produto, System.Generics.Collections, System.UITypes;

type
  TfrmProduto = class(TfrmBase)
    lblDescricao: TLabel;
    edtDescricao: TEdit;
    lblPrecoVenda: TLabel;
    edtPrecoVenda: TEdit;
    DataSource: TDataSource;
    FDMemTable: TFDMemTable;
    FDMemTableCodigo: TIntegerField;
    FDMemTableDescricao: TStringField;
    FDMemTablePrecoVenda: TCurrencyField;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure DBGridCellClick(Column: TColumn);
    procedure btnPesquisarClick(Sender: TObject);
    procedure DBGridDblClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure edtPrecoVendaKeyPress(Sender: TObject; var Key: Char);
  private
    FController: TProdutoController;
    FProdutoAtual: IProduto;
    FListaProdutos: TList<IProduto>;

    procedure ConfigurarGrid;
    procedure ConfigurarMemTable;
    procedure CarregarProdutosNoGrid(const AProdutos: TList<IProduto>);
    procedure SelecionarRegistroGrid;
  protected
    procedure CarregarDados; override;
    procedure NovoRegistro; override;
    procedure EditarRegistro; override;
    procedure ExcluirRegistro; override;
    procedure SalvarRegistro; override;
    procedure CancelarEdicao; override;
    procedure PesquisarPorCodigo(const ACodigo: string); override;
    procedure PesquisarPorDescricao(const ADescricao: string); override;
    procedure PreencherCampos; override;
    function ValidarCampos: Boolean; override;
  public
    { Public declarations }
  end;

var
  frmProduto: TfrmProduto;

implementation

uses
  Model.Connection;

{$R *.dfm}

{ TfrmProduto }

procedure TfrmProduto.FormCreate(Sender: TObject);
begin
  inherited;

  try
    FController := TProdutoController.Create;
    FProdutoAtual := nil;
    FListaProdutos := nil;
    
    ConfigurarMemTable;
    ConfigurarGrid;
    
    Caption := 'Cadastro de Produtos';
  except
    on E: Exception do
    begin
      MessageDlg('Erro ao inicializar formulário de produtos: ' + E.Message, mtError, [mbOK], 0);
      Close;
    end;
  end;
end;

procedure TfrmProduto.FormDestroy(Sender: TObject);
begin
  if Assigned(FListaProdutos) then
    FListaProdutos.Free;
    
  if Assigned(FController) then
    FController.Free;
    
  inherited;
end;

procedure TfrmProduto.ConfigurarGrid;
begin
  DBGrid.DataSource := DataSource;
  DBGrid.Columns[0].Title.Caption := 'CÓDIGO';
  DBGrid.Columns[0].Width := 80;
  DBGrid.Columns[1].Title.Caption := 'DESCRIÇÃO';
  DBGrid.Columns[1].Width := 300;
  DBGrid.Columns[2].Title.Caption := 'PREÇO VENDA';
  DBGrid.Columns[2].Width := 120;
end;

procedure TfrmProduto.ConfigurarMemTable;
begin
  FDMemTable.Close;
  FDMemTable.FieldDefs.Clear;
  
  FDMemTable.FieldDefs.Add('Codigo', ftInteger);
  FDMemTable.FieldDefs.Add('Descricao', ftString, 100);
  FDMemTable.FieldDefs.Add('PrecoVenda', ftCurrency);
  
  FDMemTable.CreateDataSet;
  DataSource.DataSet := FDMemTable;
end;

procedure TfrmProduto.CarregarProdutosNoGrid(const AProdutos: TList<IProduto>);
var
  Produto: IProduto;
begin
  FDMemTable.Close;
  FDMemTable.Open;
  FDMemTable.EmptyDataSet;
  
  if Assigned(AProdutos) then
  begin
    for Produto in AProdutos do
    begin
      FDMemTable.Append;
      FDMemTable.FieldByName('Codigo').AsInteger := Produto.Codigo;
      FDMemTable.FieldByName('Descricao').AsString := Produto.Descricao;
      FDMemTable.FieldByName('PrecoVenda').AsCurrency := Produto.PrecoVenda;
      FDMemTable.Post;
    end;
  end;
  
  FDMemTable.First;
end;

procedure TfrmProduto.SelecionarRegistroGrid;
begin
  if not FDMemTable.IsEmpty then
  begin
    RegistroSelecionado := FDMemTable.FieldByName('Codigo').AsInteger;
  end
  else
  begin
    RegistroSelecionado := 0;
  end;
end;

procedure TfrmProduto.DBGridCellClick(Column: TColumn);
begin
  SelecionarRegistroGrid;
  inherited;
end;

procedure TfrmProduto.DBGridDblClick(Sender: TObject);
begin
  SelecionarRegistroGrid;
  inherited;
end;

procedure TfrmProduto.CarregarDados;
begin
  try
    if Assigned(FListaProdutos) then
      FListaProdutos.Free;
      
    FListaProdutos := FController.ListarTodosProdutos;
    CarregarProdutosNoGrid(FListaProdutos);
    SelecionarRegistroGrid;
  except
    on E: Exception do
      raise Exception.Create('Erro ao carregar dados dos produtos: ' + E.Message);
  end;
end;

procedure TfrmProduto.NovoRegistro;
begin
  try
    FProdutoAtual := FController.NovoProduto;
    edtCodigo.Clear;
    edtDescricao.Clear;
    edtPrecoVenda.Clear;
    if edtCodigo.CanFocus then
      edtCodigo.SetFocus;
  except
    on E: Exception do
      raise Exception.Create('Erro ao criar novo produto: ' + E.Message);
  end;
end;

procedure TfrmProduto.EditarRegistro;
begin
  try
    if RegistroSelecionado <= 0 then
      raise Exception.Create('Nenhum registro selecionado para edição');

    FProdutoAtual := FController.BuscarProdutoPorCodigo(RegistroSelecionado);
    
    if FProdutoAtual = nil then
      raise Exception.Create('Produto não encontrado para edição');
      
    PreencherCampos;
  except
    on E: Exception do
      raise Exception.Create('Erro ao editar produto: ' + E.Message);
  end;
end;

procedure TfrmProduto.ExcluirRegistro;
begin
  try
    if RegistroSelecionado <= 0 then
      raise Exception.Create('Nenhum registro selecionado para exclusão');
      
    FController.ExcluirProduto(RegistroSelecionado);
  except
    on E: Exception do
      raise Exception.Create('Erro ao excluir produto: ' + E.Message);
  end;
end;

procedure TfrmProduto.SalvarRegistro;
var
  CodigoDigitado: Integer;
  PrecoVenda: Currency;
begin
  try
    if FProdutoAtual = nil then
      FProdutoAtual := FController.NovoProduto;

    if Trim(edtCodigo.Text) <> '' then
      CodigoDigitado := StrToIntDef(edtCodigo.Text, 0)
    else
      raise Exception.Create('Código é obrigatório');

    if not ModoEdicao then
    begin
      if FController.ProdutoExiste(CodigoDigitado) then
      begin
        MessageDlg('Código informado já existe na base de dados!', mtWarning, [mbOK], 0);
        if edtCodigo.CanFocus then
          edtCodigo.SetFocus;
        Exit;
      end;
    end;

    try
      if Trim(edtPrecoVenda.Text) <> '' then
        PrecoVenda := StrToCurrDef(StringReplace(edtPrecoVenda.Text, '.', '', [rfReplaceAll]), 0)
      else
        PrecoVenda := 0;
    except
      PrecoVenda := 0;
    end;
    
    FProdutoAtual.Codigo     := CodigoDigitado;
    FProdutoAtual.Descricao  := Trim(edtDescricao.Text);
    FProdutoAtual.PrecoVenda := PrecoVenda;

    if not FController.SalvarProduto(FProdutoAtual) then
      raise Exception.Create('Falha ao salvar produto');
      
    FProdutoAtual := nil;
  except
    on E: Exception do
      raise Exception.Create('Erro ao salvar produto: ' + E.Message);
  end;
end;

procedure TfrmProduto.btnAlterarClick(Sender: TObject);
begin
  SelecionarRegistroGrid;
  inherited;
end;

procedure TfrmProduto.btnExcluirClick(Sender: TObject);
begin
  SelecionarRegistroGrid;
  inherited;
end;

procedure TfrmProduto.btnPesquisarClick(Sender: TObject);
begin
  inherited;
  edtPesquisaCodigo.Clear;
  edtPesquisaDescricao.Clear;
end;

procedure TfrmProduto.CancelarEdicao;
begin
  FProdutoAtual := nil;
  edtCodigo.Clear;
  edtDescricao.Clear;
  edtPrecoVenda.Clear;
end;

procedure TfrmProduto.PesquisarPorCodigo(const ACodigo: string);
var
  Produto: IProduto;
  Lista: TList<IProduto>;
begin
  try
    Produto := FController.BuscarProdutoPorCodigo(StrToIntDef(ACodigo, 0));
    
    if Produto <> nil then
    begin
      Lista := TList<IProduto>.Create;
      try
        Lista.Add(Produto);
        CarregarProdutosNoGrid(Lista);
        SelecionarRegistroGrid;
      finally
        Lista.Free;
      end;
    end
    else
    begin
      FDMemTable.EmptyDataSet;
      RegistroSelecionado := 0;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao pesquisar produto por código: ' + E.Message);
  end;
end;

procedure TfrmProduto.PesquisarPorDescricao(const ADescricao: string);
begin
  try
    if Assigned(FListaProdutos) then
      FListaProdutos.Free;
      
    FListaProdutos := FController.BuscarProdutosPorDescricao(ADescricao);
    CarregarProdutosNoGrid(FListaProdutos);
    SelecionarRegistroGrid;
  except
    on E: Exception do
      raise Exception.Create('Erro ao pesquisar produtos por descrição: ' + E.Message);
  end;
end;

procedure TfrmProduto.PreencherCampos;
begin
  if FProdutoAtual <> nil then
  begin
    edtCodigo.Text := IntToStr(FProdutoAtual.Codigo);
    edtDescricao.Text := FProdutoAtual.Descricao;
    edtPrecoVenda.Text := CurrToStr(FProdutoAtual.PrecoVenda);
  end;
end;

function TfrmProduto.ValidarCampos: Boolean;
var
  MsgErro: string;
  PrecoVenda: Currency;
begin
  Result := False;
  MsgErro := '';

  if Trim(edtCodigo.Text) = '' then
    MsgErro := 'Código é obrigatório'
  else if StrToIntDef(edtCodigo.Text, 0) <= 0 then
    MsgErro := 'Código deve ser um número maior que zero'
  else if Trim(edtDescricao.Text) = '' then
    MsgErro := 'Descrição é obrigatória'
  else if Length(Trim(edtDescricao.Text)) < 3 then
    MsgErro := 'Descrição deve ter pelo menos 3 caracteres'
  else if Trim(edtPrecoVenda.Text) = '' then
    MsgErro := 'Preço de venda é obrigatório'
  else
  begin
    try
      PrecoVenda := StrToCurrDef(StringReplace(edtPrecoVenda.Text, '.', '', [rfReplaceAll]), -1);
      if PrecoVenda < 0 then
        MsgErro := 'Preço de venda deve ser um valor válido maior ou igual a zero';
    except
      MsgErro := 'Preço de venda deve ser um valor numérico válido';
    end;
  end;
  
  if MsgErro <> '' then
  begin
    MessageDlg(MsgErro, mtWarning, [mbOK], 0);
    Result := False;
  end
  else
    Result := True;
end;

procedure TfrmProduto.edtPrecoVendaKeyPress(Sender: TObject; var Key: Char);
begin
  if not (Key in ['0'..'9', ',', '.', #8]) then
    Key := #0;
end;

end.