unit View.Pedido;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, View.Base, Data.DB, Vcl.Grids, Vcl.DBGrids,
  Vcl.ComCtrls, Vcl.ToolWin, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Mask, Vcl.DBCtrls,
  System.Generics.Collections, Controller.Pedido, Model.Pedido, Model.Interfaces,
  Vcl.Buttons, FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param,
  FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf,
  FireDAC.Stan.Async, FireDAC.DApt, FireDAC.Comp.DataSet, FireDAC.Comp.Client,
  System.UITypes;

type
  TfrmPedido = class(TfrmBase)
    pnlCabecalho: TPanel;
    lblNumeroPedido: TLabel;
    edtNumeroPedido: TEdit;
    lblCodigoCliente: TLabel;
    edtCodigoCliente: TEdit;
    btnBuscarCliente: TButton;
    lblNomeCliente: TLabel;
    edtNomeCliente: TEdit;
    lblDataPedido: TLabel;
    edtDataPedido: TDateTimePicker;
    btnCancelarPedido: TButton;
    pnlItens: TPanel;
    lblItens: TLabel;
    pnlItemControls: TPanel;
    lblCodigoProduto: TLabel;
    edtCodigoProduto: TEdit;
    btnBuscarProduto: TButton;
    lblDescricaoProduto: TLabel;
    edtDescricaoProduto: TEdit;
    lblQuantidade: TLabel;
    edtQuantidade: TEdit;
    lblValorUnitario: TLabel;
    edtValorUnitario: TEdit;
    lblTotalItem: TLabel;
    edtTotalItem: TEdit;
    btnAdicionarItem: TButton;
    btnRemoverItem: TButton;
    grdItens: TStringGrid;
    pnlTotal: TPanel;
    lblTotalPedido: TLabel;
    edtTotalPedido: TEdit;
    DataSource: TDataSource;
    FDMemTable: TFDMemTable;
    FDMemTableNumeroPedido: TIntegerField;
    FDMemTableCodigoCliente: TIntegerField;
    FDMemTableNomeCliente: TStringField;
    FDMemTableDataPedido: TDateField;
    FDMemTableValorTotal: TCurrencyField;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnNovoClick(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure btnBuscarClienteClick(Sender: TObject);
    procedure btnBuscarProdutoClick(Sender: TObject);
    procedure btnAdicionarItemClick(Sender: TObject);
    procedure btnRemoverItemClick(Sender: TObject);
    procedure btnSalvarItemClick(Sender: TObject);
    procedure btnCancelarPedidoClick(Sender: TObject);
    procedure edtCodigoClienteExit(Sender: TObject);
    procedure edtCodigoProdutoExit(Sender: TObject);
    procedure edtQuantidadeExit(Sender: TObject);
    procedure edtValorUnitarioExit(Sender: TObject);
    procedure grdItensSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
    procedure grdItensDblClick(Sender: TObject);
    procedure DBGridCellClick(Column: TColumn);
    procedure DBGridDblClick(Sender: TObject);
    procedure btnAlterarClick(Sender: TObject);
    procedure PageControlChange(Sender: TObject);
  private
    FController: TControllerPedido;
    FPedidoAtual: IPedido;
    FItemSelecionado: Integer;
    FListaPedidos: TList<IPedido>;
    
    procedure ConfigurarGrid;
    procedure ConfigurarMemTable;
    procedure LimparCampos;
    procedure LimparCamposItem;
    procedure CarregarPedido(const ANumeroPedido: Integer);
    procedure CarregarItensNoGrid;
    procedure CarregarPedidosNoGrid(const APedidos: TList<IPedido>);
    procedure SelecionarRegistroGrid;
    procedure CalcularTotalItem;
    procedure CalcularTotalPedido;
    procedure BuscarCliente(const ACodigoCliente: Integer);
    procedure BuscarProduto(const ACodigoProduto: Integer);
    procedure CarregarItemParaEdicao(const ARow: Integer);
    procedure AtualizarVisibilidadeBotaoCancelar;
  protected
    function ValidarCampos: Boolean; override;
  private
    function ValidarCamposItem: Boolean;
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
    procedure HabilitarControles(AHabilitar: Boolean);
  public
    { Public declarations }
  end;

var
  frmPedido: TfrmPedido;

implementation

{$R *.dfm}

{ TfrmPedido }

procedure TfrmPedido.FormCreate(Sender: TObject);
begin
  inherited;
  FController := TControllerPedido.Create;
  FItemSelecionado := -1;
  FListaPedidos := nil;
  
  ConfigurarMemTable;
  ConfigurarGrid;
  LimparCampos;
end;

procedure TfrmPedido.FormDestroy(Sender: TObject);
begin
  if Assigned(FListaPedidos) then
    FListaPedidos.Free;
    
  if Assigned(FController) then
    FController.Free;
  inherited;
end;

procedure TfrmPedido.ConfigurarGrid;
begin
  DBGrid.DataSource     := DataSource;
  grdItens.ColCount     := 6;
  grdItens.RowCount     := 2;
  grdItens.FixedRows    := 1;
  grdItens.Cells[0, 0]  := 'Código';
  grdItens.Cells[1, 0]  := 'Descrição';
  grdItens.Cells[2, 0]  := 'Quantidade';
  grdItens.Cells[3, 0]  := 'Valor Unit.';
  grdItens.Cells[4, 0]  := 'Total Item';
  grdItens.Cells[5, 0]  := 'Seq';
  grdItens.ColWidths[0] := 60;  // Código
  grdItens.ColWidths[1] := 200; // Descrição
  grdItens.ColWidths[2] := 80;  // Quantidade
  grdItens.ColWidths[3] := 80;  // Valor Unit.
  grdItens.ColWidths[4] := 80;  // Total Item
  grdItens.ColWidths[5] := 40;  // Seq
end;

procedure TfrmPedido.LimparCampos;
begin
  edtNumeroPedido.Text := '0';
  edtCodigoCliente.Text := '';
  edtNomeCliente.Text := '';
  edtDataPedido.Date := Date;
  edtTotalPedido.Text := '0,00';
  grdItens.RowCount := 2;
  LimparCamposItem;
  FPedidoAtual := nil;
  FItemSelecionado := -1;
  AtualizarVisibilidadeBotaoCancelar;
end;

procedure TfrmPedido.LimparCamposItem;
begin
  edtCodigoProduto.Text := '';
  edtDescricaoProduto.Text := '';
  edtQuantidade.Text := '1';
  edtValorUnitario.Text := '0,00';
  edtTotalItem.Text := '0,00';
end;

procedure TfrmPedido.CarregarDados;
begin
  try
    if Assigned(FListaPedidos) then
      FListaPedidos.Free;

    FListaPedidos := FController.ListarPedidos;
    CarregarPedidosNoGrid(FListaPedidos);
    SelecionarRegistroGrid;
  except
    on E: Exception do
      raise Exception.Create('Erro ao carregar dados dos pedidos: ' + E.Message);
  end;
end;

procedure TfrmPedido.HabilitarControles(AHabilitar: Boolean);
begin
  inherited;

  edtCodigoCliente.Enabled := AHabilitar;
  btnBuscarCliente.Enabled := AHabilitar;
  edtDataPedido.Enabled := AHabilitar;
  edtCodigoProduto.Enabled := AHabilitar;
  btnBuscarProduto.Enabled := AHabilitar;
  edtQuantidade.Enabled := AHabilitar;
  edtValorUnitario.Enabled := AHabilitar;
  btnAdicionarItem.Enabled := AHabilitar;
  btnRemoverItem.Enabled := AHabilitar;
end;

procedure TfrmPedido.btnNovoClick(Sender: TObject);
begin
  inherited;
  LimparCampos;
  FPedidoAtual := FController.CriarPedido;
  edtCodigoCliente.SetFocus;
end;

procedure TfrmPedido.btnSalvarClick(Sender: TObject);
begin
  if not ValidarCampos then
    Exit;

  try
    if not Assigned(FPedidoAtual) then
      FPedidoAtual := FController.CriarPedido;

    FPedidoAtual.NumeroPedido := StrToIntDef(edtNumeroPedido.Text, 0);
    FPedidoAtual.CodigoCliente := StrToInt(edtCodigoCliente.Text);
    FPedidoAtual.DataPedido := edtDataPedido.Date;
    FPedidoAtual.NomeCliente := edtNomeCliente.Text;

    CalcularTotalPedido;

    if FController.SalvarPedido(FPedidoAtual) then
    begin
      ShowMessage('Pedido salvo com sucesso!');
      edtNumeroPedido.Text := IntToStr(FPedidoAtual.NumeroPedido);
      inherited;
    end
    else
      ShowMessage('Erro ao salvar pedido.');
  except
    on E: Exception do
      ShowMessage('Erro ao salvar pedido: ' + E.Message);
  end;
end;

procedure TfrmPedido.btnExcluirClick(Sender: TObject);
var
  NumeroPedido: Integer;
begin
  NumeroPedido := StrToIntDef(edtNumeroPedido.Text, 0);
  if NumeroPedido = 0 then
  begin
    ShowMessage('Selecione um pedido para excluir.');
    Exit;
  end;

  if MessageDlg('Deseja realmente excluir este pedido?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      if FController.ExcluirPedido(NumeroPedido) then
      begin
        ShowMessage('Pedido excluído com sucesso!');
        LimparCampos;
        inherited;
      end
      else
        ShowMessage('Erro ao excluir pedido.');
    except
      on E: Exception do
        ShowMessage('Erro ao excluir pedido: ' + E.Message);
    end;
  end;
end;

procedure TfrmPedido.btnBuscarClienteClick(Sender: TObject);
var
  CodigoCliente: Integer;
begin
  CodigoCliente := StrToIntDef(edtCodigoCliente.Text, 0);
  if CodigoCliente > 0 then
    BuscarCliente(CodigoCliente);
end;

procedure TfrmPedido.btnBuscarProdutoClick(Sender: TObject);
var
  CodigoProduto: Integer;
begin
  CodigoProduto := StrToIntDef(edtCodigoProduto.Text, 0);
  if CodigoProduto > 0 then
    BuscarProduto(CodigoProduto);
end;

procedure TfrmPedido.btnAdicionarItemClick(Sender: TObject);
var
  Item: IItemPedido;
begin
  if not ValidarCamposItem then
    Exit;

  try
    if not Assigned(FPedidoAtual) then
      FPedidoAtual := FController.CriarPedido;

    Item := FController.CriarItemPedido;
    Item.CodigoProduto := StrToInt(edtCodigoProduto.Text);
    Item.DescricaoProduto := edtDescricaoProduto.Text;
    Item.Quantidade := StrToInt(edtQuantidade.Text);
    Item.ValorUnitario := StrToCurr(StringReplace(edtValorUnitario.Text, '.', '', [rfReplaceAll]));

    FPedidoAtual.AdicionarItem(Item);

    CarregarItensNoGrid;
    CalcularTotalPedido;
    LimparCamposItem;
    edtCodigoProduto.SetFocus;
  except
    on E: Exception do
      ShowMessage('Erro ao adicionar item: ' + E.Message);
  end;
end;

procedure TfrmPedido.btnAlterarClick(Sender: TObject);
begin
  LimparCampos;
  inherited;
  AtualizarVisibilidadeBotaoCancelar;
end;

procedure TfrmPedido.btnRemoverItemClick(Sender: TObject);
var
  Row: Integer;
  IdItem: Integer;
begin
  Row := grdItens.Row;
  if (Row < 1) or (Row >= grdItens.RowCount) then
  begin
    ShowMessage('Selecione um item para remover.');
    Exit;
  end;

  try
    IdItem := StrToIntDef(grdItens.Cells[0, Row], 0);
    if Assigned(FPedidoAtual) then
    begin
      FPedidoAtual.RemoverItem(IdItem);
      CarregarItensNoGrid;
      CalcularTotalPedido;
      LimparCamposItem;
    end;
  except
    on E: Exception do
      ShowMessage('Erro ao remover item: ' + E.Message);
  end;
end;

procedure TfrmPedido.btnSalvarItemClick(Sender: TObject);
begin
  try
    if not Assigned(FPedidoAtual) then
    begin
      ShowMessage('Não há pedido para salvar.');
      Exit;
    end;

    if FPedidoAtual.Itens.Count = 0 then
    begin
      ShowMessage('Adicione pelo menos um item antes de salvar.');
      Exit;
    end;

    if StrToIntDef(edtCodigoCliente.Text, 0) <= 0 then
    begin
      ShowMessage('Informe o código do cliente.');
      edtCodigoCliente.SetFocus;
      Exit;
    end;

    FPedidoAtual.CodigoCliente := StrToIntDef(edtCodigoCliente.Text, 0);
    FPedidoAtual.DataPedido := edtDataPedido.Date;
    FController.SalvarPedido(FPedidoAtual);

    ShowMessage('Pedido e itens salvos com sucesso!');
    CarregarDados;

    PageControl.ActivePageIndex := 0;
  except
    on E: Exception do
      ShowMessage('Erro ao salvar pedido: ' + E.Message);
  end;
end;

procedure TfrmPedido.edtCodigoClienteExit(Sender: TObject);
var
  CodigoCliente: Integer;
begin
  CodigoCliente := StrToIntDef(edtCodigoCliente.Text, 0);
  if CodigoCliente > 0 then
    BuscarCliente(CodigoCliente);
  
  AtualizarVisibilidadeBotaoCancelar;
end;

procedure TfrmPedido.edtCodigoProdutoExit(Sender: TObject);
var
  CodigoProduto: Integer;
begin
  CodigoProduto := StrToIntDef(edtCodigoProduto.Text, 0);
  if CodigoProduto > 0 then
    BuscarProduto(CodigoProduto);
end;

procedure TfrmPedido.edtQuantidadeExit(Sender: TObject);
begin
  CalcularTotalItem;
end;

procedure TfrmPedido.edtValorUnitarioExit(Sender: TObject);
begin
  CalcularTotalItem;
end;

procedure TfrmPedido.grdItensSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
begin
  if ARow > 0 then
    FItemSelecionado := ARow;
end;

procedure TfrmPedido.grdItensDblClick(Sender: TObject);
begin
  if grdItens.Row > 0 then
    CarregarItemParaEdicao(grdItens.Row);
end;

procedure TfrmPedido.CarregarPedido(const ANumeroPedido: Integer);
var
  Pedido: IPedido;
begin
  try
    Pedido := FController.BuscarPedido(ANumeroPedido);
    if Assigned(Pedido) then
    begin
      FPedidoAtual := Pedido;
      
      edtNumeroPedido.Text := IntToStr(Pedido.NumeroPedido);
      edtCodigoCliente.Text := IntToStr(Pedido.CodigoCliente);
      edtNomeCliente.Text := Pedido.NomeCliente;
      edtDataPedido.Date := Pedido.DataPedido;
      edtTotalPedido.Text := FormatCurr('#,##0.00', Pedido.TotalPedido);
      
      CarregarItensNoGrid;
    end
    else
    begin
      ShowMessage('Pedido não encontrado.');
      LimparCampos;
    end;
  except
    on E: Exception do
      ShowMessage('Erro ao carregar pedido: ' + E.Message);
  end;
end;

procedure TfrmPedido.CarregarItensNoGrid;
var
  I: Integer;
  Item: IItemPedido;
begin
  if not Assigned(FPedidoAtual) then
    Exit;

  if FPedidoAtual.Itens.Count = 0 then
    grdItens.RowCount := 2
  else
    grdItens.RowCount := FPedidoAtual.Itens.Count + 1;
  
  for I := 0 to FPedidoAtual.Itens.Count - 1 do
  begin
    Item := FPedidoAtual.Itens[I];
    grdItens.Cells[0, I + 1] := IntToStr(Item.IdItem);
    grdItens.Cells[1, I + 1] := Item.DescricaoProduto;
    grdItens.Cells[2, I + 1] := IntToStr(Item.Quantidade);
    grdItens.Cells[3, I + 1] := FormatCurr('#,##0.00', Item.ValorUnitario);
    grdItens.Cells[4, I + 1] := FormatCurr('#,##0.00', Item.TotalItem);
    grdItens.Cells[5, I + 1] := IntToStr(Item.CodigoProduto);
  end;
end;

procedure TfrmPedido.CalcularTotalItem;
var
  Quantidade: Integer;
  ValorUnitario: Currency;
begin
  try
    Quantidade := StrToIntDef(edtQuantidade.Text, 0);
    ValorUnitario := StrToCurrDef(StringReplace(edtValorUnitario.Text, '.', '', [rfReplaceAll]), 0);
    edtTotalItem.Text := FormatCurr('#,##0.00', Quantidade * ValorUnitario);
  except
    edtTotalItem.Text := '0,00';
  end;
end;

procedure TfrmPedido.CalcularTotalPedido;
begin
  if Assigned(FPedidoAtual) then
    edtTotalPedido.Text := FormatCurr('#,##0.00', FPedidoAtual.CalcularTotal);
end;

procedure TfrmPedido.BuscarCliente(const ACodigoCliente: Integer);
var
  NomeCliente: string;
begin
  try
    NomeCliente := FController.BuscarNomeCliente(ACodigoCliente);
    if NomeCliente <> '' then
      edtNomeCliente.Text := NomeCliente
    else
    begin
      edtNomeCliente.Text := '';
      ShowMessage('Cliente não encontrado.');
      edtCodigoCliente.SetFocus;
    end;
  except
    on E: Exception do
      ShowMessage('Erro ao buscar cliente: ' + E.Message);
  end;
end;

procedure TfrmPedido.BuscarProduto(const ACodigoProduto: Integer);
var
  ProdutoInfo: TProdutoInfo;
begin
  try
    ProdutoInfo := FController.BuscarProduto(ACodigoProduto);
    if ProdutoInfo.Codigo > 0 then
    begin
      edtDescricaoProduto.Text := ProdutoInfo.Descricao;
      edtValorUnitario.Text := FormatCurr('#,##0.00', ProdutoInfo.PrecoVenda);
      CalcularTotalItem;
    end
    else
    begin
      edtDescricaoProduto.Text := '';
      edtValorUnitario.Text := '0,00';
      edtTotalItem.Text := '0,00';
      ShowMessage('Produto não encontrado.');
      edtCodigoProduto.SetFocus;
    end;
  except
    on E: Exception do
      ShowMessage('Erro ao buscar produto: ' + E.Message);
  end;
end;

procedure TfrmPedido.CarregarItemParaEdicao(const ARow: Integer);
begin
  if (ARow < 1) or (ARow >= grdItens.RowCount) then
    Exit;
    
  edtCodigoProduto.Text    := grdItens.Cells[1, ARow];
  edtDescricaoProduto.Text := grdItens.Cells[2, ARow];
  edtQuantidade.Text       := grdItens.Cells[3, ARow];
  edtValorUnitario.Text    := grdItens.Cells[4, ARow];
  edtTotalItem.Text        := grdItens.Cells[5, ARow];
end;

function TfrmPedido.ValidarCampos: Boolean;
begin
  Result := False;
  
  if Trim(edtCodigoCliente.Text) = '' then
  begin
    ShowMessage('Código do cliente deve ser informado.');
    edtCodigoCliente.SetFocus;
    Exit;
  end;
  
  if StrToIntDef(edtCodigoCliente.Text, 0) <= 0 then
  begin
    ShowMessage('Código do cliente deve ser um número válido.');
    edtCodigoCliente.SetFocus;
    Exit;
  end;
  
  if Trim(edtNomeCliente.Text) = '' then
  begin
    ShowMessage('Cliente não encontrado. Verifique o código informado.');
    edtCodigoCliente.SetFocus;
    Exit;
  end;
  
  if Assigned(FPedidoAtual) and (FPedidoAtual.Itens.Count = 0) then
  begin
    ShowMessage('Pedido deve ter pelo menos um item.');
    edtCodigoProduto.SetFocus;
    Exit;
  end;
  
  Result := True;
end;

function TfrmPedido.ValidarCamposItem: Boolean;
begin
  Result := False;
  
  if Trim(edtCodigoProduto.Text) = '' then
  begin
    ShowMessage('Código do produto deve ser informado.');
    edtCodigoProduto.SetFocus;
    Exit;
  end;
  
  if StrToIntDef(edtCodigoProduto.Text, 0) <= 0 then
  begin
    ShowMessage('Código do produto deve ser um número válido.');
    edtCodigoProduto.SetFocus;
    Exit;
  end;
  
  if Trim(edtDescricaoProduto.Text) = '' then
  begin
    ShowMessage('Produto não encontrado. Verifique o código informado.');
    edtCodigoProduto.SetFocus;
    Exit;
  end;
  
  if StrToIntDef(edtQuantidade.Text, 0) <= 0 then
  begin
    ShowMessage('Quantidade deve ser maior que zero.');
    edtQuantidade.SetFocus;
    Exit;
  end;
  
  if StrToCurrDef(StringReplace(edtValorUnitario.Text, '.', '', [rfReplaceAll]), 0) <= 0 then
  begin
    ShowMessage('Valor unitário deve ser maior que zero.');
    edtValorUnitario.SetFocus;
    Exit;
  end;
  
  Result := True;
end;

procedure TfrmPedido.ConfigurarMemTable;
begin
  FDMemTable.Close;
  FDMemTable.FieldDefs.Clear;
  FDMemTable.FieldDefs.Add('NumeroPedido', ftInteger);
  FDMemTable.FieldDefs.Add('CodigoCliente', ftInteger);
  FDMemTable.FieldDefs.Add('NomeCliente', ftString, 100);
  FDMemTable.FieldDefs.Add('DataPedido', ftDate);
  FDMemTable.FieldDefs.Add('ValorTotal', ftCurrency);
  FDMemTable.CreateDataSet;
  FDMemTable.Open;
end;

procedure TfrmPedido.CarregarPedidosNoGrid(const APedidos: TList<IPedido>);
var
  Pedido: IPedido;
  I: Integer;
begin
  FDMemTable.Close;
  FDMemTable.Open;
  FDMemTable.EmptyDataSet;
  
  if Assigned(APedidos) then
  begin
    for I := 0 to APedidos.Count - 1 do
    begin
      Pedido := APedidos[I];
      FDMemTable.Append;
      FDMemTable.FieldByName('NumeroPedido').AsInteger  := Pedido.NumeroPedido;
      FDMemTable.FieldByName('CodigoCliente').AsInteger := Pedido.CodigoCliente;
      FDMemTable.FieldByName('NomeCliente').AsString    := Pedido.NomeCliente;
      FDMemTable.FieldByName('DataPedido').AsDateTime   := Pedido.DataPedido;
      FDMemTable.FieldByName('ValorTotal').AsCurrency   := Pedido.TotalPedido;
      FDMemTable.Post;
    end;
  end;
  
  FDMemTable.First;
end;

procedure TfrmPedido.SelecionarRegistroGrid;
begin
  if not FDMemTable.IsEmpty then
  begin
    RegistroSelecionado := FDMemTable.FieldByName('NumeroPedido').AsInteger;
  end
  else
  begin
    RegistroSelecionado := 0;
  end;
end;

procedure TfrmPedido.NovoRegistro;
begin
  try
    FPedidoAtual := FController.CriarPedido;
    edtCodigo.Clear;
    edtNumeroPedido.Text := '0';
    edtCodigoCliente.Clear;
    edtNomeCliente.Clear;
    edtDataPedido.Date := Now;
    edtTotalPedido.Text := '0,00';

    grdItens.RowCount := 2;
    LimparCamposItem;

    if edtCodigoCliente.CanFocus then
      edtCodigoCliente.SetFocus;
  except
    on E: Exception do
      raise Exception.Create('Erro ao criar novo pedido: ' + E.Message);
  end;
end;

procedure TfrmPedido.EditarRegistro;
begin
  try
    if RegistroSelecionado <= 0 then
      raise Exception.Create('Nenhum registro selecionado para edição');

    CarregarPedido(RegistroSelecionado);
    
    if FPedidoAtual = nil then
      raise Exception.Create('Pedido não encontrado para edição');
      
    PreencherCampos;
  except
    on E: Exception do
      raise Exception.Create('Erro ao editar pedido: ' + E.Message);
  end;
end;

procedure TfrmPedido.ExcluirRegistro;
begin
  try
    if RegistroSelecionado <= 0 then
      raise Exception.Create('Nenhum registro selecionado para exclusão');
      
    if MessageDlg('Deseja realmente excluir o pedido ' + IntToStr(RegistroSelecionado) + '?', 
                  mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      FController.ExcluirPedido(RegistroSelecionado);
      CarregarDados;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao excluir pedido: ' + E.Message);
  end;
end;

procedure TfrmPedido.SalvarRegistro;
begin
  try
    if not ValidarCampos then
      Exit;
      
    FPedidoAtual.CodigoCliente := StrToIntDef(edtCodigoCliente.Text, 0);
    FPedidoAtual.DataPedido := edtDataPedido.Date;
    FController.SalvarPedido(FPedidoAtual);
    ShowMessage('Pedido salvo com sucesso!');
    CarregarDados;
  except
    on E: Exception do
      raise Exception.Create('Erro ao salvar pedido: ' + E.Message);
  end;
end;

procedure TfrmPedido.CancelarEdicao;
begin
  try
    LimparCampos;
    FPedidoAtual := nil;
  except
    on E: Exception do
      raise Exception.Create('Erro ao cancelar edição: ' + E.Message);
  end;
end;

procedure TfrmPedido.PageControlChange(Sender: TObject);
begin
  inherited;
  AtualizarVisibilidadeBotaoCancelar;
end;

procedure TfrmPedido.PesquisarPorCodigo(const ACodigo: string);
var
  Codigo: Integer;
  PedidoEncontrado: IPedido;
begin
  try
    Codigo := StrToIntDef(ACodigo, 0);
    if Codigo <= 0 then
    begin
      ShowMessage('Código inválido.');
      Exit;
    end;
    
    PedidoEncontrado := FController.BuscarPedido(Codigo);
    if PedidoEncontrado <> nil then
    begin
      FPedidoAtual := PedidoEncontrado;
      PreencherCampos;
      AtualizarVisibilidadeBotaoCancelar;
      PageControl.ActivePage := tsCadastro;
    end
    else
    begin
      ShowMessage('Pedido não encontrado.');
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao pesquisar pedido por código: ' + E.Message);
  end;
end;

procedure TfrmPedido.PesquisarPorDescricao(const ADescricao: string);
var
  PedidosFiltrados: TList<IPedido>;
begin
  try
    if Trim(ADescricao) = '' then
    begin
      CarregarDados;
      Exit;
    end;
    
    PedidosFiltrados := TList<IPedido>.Create;
    try
      CarregarDados;
    finally
      PedidosFiltrados.Free;
    end;
  except
    on E: Exception do
      raise Exception.Create('Erro ao pesquisar pedido por descrição: ' + E.Message);
  end;
end;

procedure TfrmPedido.PreencherCampos;
begin
  try
    if FPedidoAtual = nil then
      Exit;
      
    edtCodigo.Text        := IntToStr(FPedidoAtual.NumeroPedido);
    edtNumeroPedido.Text  := IntToStr(FPedidoAtual.NumeroPedido);
    edtCodigoCliente.Text := IntToStr(FPedidoAtual.CodigoCliente);
    edtNomeCliente.Text   := FPedidoAtual.NomeCliente;
    edtDataPedido.Date    := FPedidoAtual.DataPedido;
    edtTotalPedido.Text   := FormatCurr('#,##0.00', FPedidoAtual.TotalPedido);
    CarregarItensNoGrid;
  except
    on E: Exception do
      raise Exception.Create('Erro ao preencher campos: ' + E.Message);
  end;
end;

procedure TfrmPedido.AtualizarVisibilidadeBotaoCancelar;
begin
  btnCancelarPedido.Visible := Trim(edtCodigoCliente.Text) = '';
end;

procedure TfrmPedido.btnCancelarPedidoClick(Sender: TObject);
begin
  try
    if MessageDlg('Deseja cancelar o pedido atual? Todos os dados não salvos serão perdidos.',
                  mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      LimparCampos;
      ShowMessage('Pedido cancelado com sucesso!');
      PageControl.ActivePageIndex := 0;
    end;
  except
    on E: Exception do
      ShowMessage('Erro ao cancelar pedido: ' + E.Message);
  end;
end;

procedure TfrmPedido.DBGridCellClick(Column: TColumn);
begin
  SelecionarRegistroGrid;
  inherited;
end;

procedure TfrmPedido.DBGridDblClick(Sender: TObject);
begin
  SelecionarRegistroGrid;
  inherited;
end;

end.