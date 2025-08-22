unit View.ConsultaPedidos;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  Vcl.Grids, Vcl.DBGrids, Data.DB, Vcl.Buttons, Vcl.Mask, FireDAC.Comp.Client,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys,
  FireDAC.Phys.SQLite, FireDAC.Phys.SQLiteDef, FireDAC.Stan.ExprFuncs,
  FireDAC.Phys.SQLiteWrapper.Stat, FireDAC.DatS, FireDAC.DApt.Intf,
  FireDAC.DApt, FireDAC.Comp.DataSet, FireDAC.Stan.Param, FireDAC.Stan.Error,
  FireDAC.Stan.Intf, FireDAC.UI.Intf, FireDAC.VCLUI.Wait, FireDAC.Comp.UI,
  Model.Interfaces, Controller.Pedido, System.Generics.Collections, Model.Cliente, Model.Pedido,
  FireDAC.Stan.Option, FireDAC.Phys.Intf;

type
  TfrmConsultaPedidos = class(TForm)
    pnlTop: TPanel;
    pnlButtons: TPanel;
    btnPesquisar: TBitBtn;
    btnSair: TBitBtn;
    pnlPesquisa: TPanel;
    lblFiltros: TLabel;
    lblCodigoCliente: TLabel;
    edtCodigoCliente: TEdit;
    btnBuscarCliente: TBitBtn;
    lblNomeCliente: TLabel;
    edtNomeCliente: TEdit;
    lblDataInicio: TLabel;
    dtpDataInicio: TDateTimePicker;
    lblDataFim: TLabel;
    dtpDataFim: TDateTimePicker;
    chkTodosPedidos: TCheckBox;
    pnlGrids: TPanel;
    DBGridPedidos: TDBGrid;
    Splitter: TSplitter;
    DBGridItens: TDBGrid;
    DataSource: TDataSource;
    FDMemTable: TFDMemTable;
    FDMemTableNumeroPedido: TIntegerField;
    FDMemTableCodigoCliente: TIntegerField;
    FDMemTableNomeCliente: TStringField;
    FDMemTableDataPedido: TDateField;
    FDMemTableValorTotal: TCurrencyField;
    DataSourceItens: TDataSource;
    FDMemTableItens: TFDMemTable;
    FDMemTableItensCodigoProduto: TIntegerField;
    FDMemTableItensNomeProduto: TStringField;
    FDMemTableItensQuantidade: TFloatField;
    FDMemTableItensValorUnitario: TCurrencyField;
    FDMemTableItensValorTotal: TCurrencyField;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btnPesquisarClick(Sender: TObject);
    procedure btnSairClick(Sender: TObject);
    procedure btnBuscarClienteClick(Sender: TObject);
    procedure edtCodigoClienteExit(Sender: TObject);
    procedure chkTodosPedidosClick(Sender: TObject);
    procedure DBGridPedidosClick(Column: TColumn);
  private
    FController: TControllerPedido;
    FListaPedidos: TList<IPedido>;
    
    procedure ConfigurarGrid;
    procedure ConfigurarMemTable;
    procedure ConfigurarMemTableItens;
    procedure LimparCampos;
    procedure CarregarPedidosNoGrid(const APedidos: TList<IPedido>);
    procedure CarregarItensDoGrid(ANumeroPedido: Integer);
    procedure HabilitarFiltros(AHabilitar: Boolean);
    procedure BuscarCliente;
    procedure ConsultarPedidos;
    procedure PesquisaCodigoCliente;
  public
    { Public declarations }
  end;

var
  frmConsultaPedidos: TfrmConsultaPedidos;

implementation

uses
  View.Cliente, System.UITypes;

{$R *.dfm}

procedure TfrmConsultaPedidos.FormCreate(Sender: TObject);
begin
  FController := TControllerPedido.Create;
  FListaPedidos := nil;

  ConfigurarMemTable;
  ConfigurarMemTableItens;
  ConfigurarGrid;
  LimparCampos;

  dtpDataInicio.Date := Date - 30;
  dtpDataFim.Date := Date;
end;

procedure TfrmConsultaPedidos.FormDestroy(Sender: TObject);
begin
  if Assigned(FListaPedidos) then
    FListaPedidos.Free;

  if Assigned(FController) then
    FController.Free;
  inherited;
end;

procedure TfrmConsultaPedidos.ConfigurarGrid;
begin
  DBGridPedidos.DataSource := DataSource;
  DBGridItens.DataSource := DataSourceItens;
end;

procedure TfrmConsultaPedidos.ConfigurarMemTable;
begin
  FDMemTable.Close;
  FDMemTable.FieldDefs.Clear;

  FDMemTable.FieldDefs.Add('NumeroPedido', ftInteger);
  FDMemTable.FieldDefs.Add('CodigoCliente', ftInteger);
  FDMemTable.FieldDefs.Add('NomeCliente', ftString, 100);
  FDMemTable.FieldDefs.Add('DataPedido', ftDate);
  FDMemTable.FieldDefs.Add('ValorTotal', ftCurrency);

  FDMemTable.CreateDataSet;
  DataSource.DataSet := FDMemTable;
end;

procedure TfrmConsultaPedidos.ConfigurarMemTableItens;
begin
  FDMemTableItens.Close;
  FDMemTableItens.FieldDefs.Clear;

  FDMemTableItens.FieldDefs.Add('CodigoProduto', ftInteger);
  FDMemTableItens.FieldDefs.Add('NomeProduto', ftString, 100);
  FDMemTableItens.FieldDefs.Add('Quantidade', ftFloat);
  FDMemTableItens.FieldDefs.Add('ValorUnitario', ftCurrency);
  FDMemTableItens.FieldDefs.Add('ValorTotal', ftCurrency);

  FDMemTableItens.CreateDataSet;
  DataSourceItens.DataSet := FDMemTableItens;
end;

procedure TfrmConsultaPedidos.LimparCampos;
begin
  edtCodigoCliente.Text := '';
  edtNomeCliente.Text := '';
  chkTodosPedidos.Checked := False;

  FDMemTable.Close;
  FDMemTable.Open;
  FDMemTable.EmptyDataSet;

  FDMemTableItens.Close;
  FDMemTableItens.Open;
  FDMemTableItens.EmptyDataSet;

  HabilitarFiltros(True);
end;

procedure TfrmConsultaPedidos.CarregarPedidosNoGrid(const APedidos: TList<IPedido>);
var
  Pedido: IPedido;
begin
  FDMemTable.Close;
  FDMemTable.Open;
  FDMemTable.EmptyDataSet;

  if Assigned(APedidos) then
  begin
    for Pedido in APedidos do
    begin
      FDMemTable.Append;
      FDMemTable.FieldByName('NumeroPedido').AsInteger := Pedido.NumeroPedido;
      FDMemTable.FieldByName('CodigoCliente').AsInteger := Pedido.CodigoCliente;
      FDMemTable.FieldByName('NomeCliente').AsString := Pedido.NomeCliente;
      FDMemTable.FieldByName('DataPedido').AsDateTime := Pedido.DataPedido;
      FDMemTable.FieldByName('ValorTotal').AsCurrency := Pedido.TotalPedido;
      FDMemTable.Post;
    end;
  end;

  FDMemTable.First;
end;

procedure TfrmConsultaPedidos.HabilitarFiltros(AHabilitar: Boolean);
begin
  edtCodigoCliente.Enabled := AHabilitar;
  btnBuscarCliente.Enabled := AHabilitar;
  dtpDataInicio.Enabled := AHabilitar;
  dtpDataFim.Enabled := AHabilitar;
end;

procedure TfrmConsultaPedidos.BuscarCliente;
var
  frmCliente: TfrmCliente;
begin
  try
    frmCliente := TfrmCliente.Create(Self);
    try
      frmCliente.ShowModal;

      if frmCliente.CodigoSelecionado > 0 then
      begin
        edtCodigoCliente.Text := IntToStr(frmCliente.CodigoSelecionado);
        edtCodigoClienteExit(nil);
      end;
    finally
      frmCliente.Free;
    end;
  except
    on E: Exception do
      ShowMessage('Erro ao abrir tela de clientes: ' + E.Message);
  end;
end;

procedure TfrmConsultaPedidos.ConsultarPedidos;
var
  CodigoCliente: Integer;
begin
  try
    if Assigned(FListaPedidos) then
      FListaPedidos.Free;

    if chkTodosPedidos.Checked or (Trim(edtCodigoCliente.Text) = '') then
      FListaPedidos := FController.ListarPedidosPorPeriodo(dtpDataInicio.Date, dtpDataFim.Date)
    else
    begin
      CodigoCliente := StrToIntDef(edtCodigoCliente.Text, 0);
      if CodigoCliente <= 0 then
      begin
        ShowMessage('Código do cliente inválido.');
        edtCodigoCliente.SetFocus;
        Exit;
      end;

      FListaPedidos := FController.ListarPedidosPorCliente(CodigoCliente, dtpDataInicio.Date, dtpDataFim.Date);
    end;

    CarregarPedidosNoGrid(FListaPedidos);

    if FDMemTable.RecordCount = 0 then
    begin
      FDMemTableItens.Close;
      FDMemTableItens.Open;
      FDMemTableItens.EmptyDataSet;
      ShowMessage('Nenhum pedido encontrado para os filtros informados.');
    end;
  except
    on E: Exception do
      ShowMessage('Erro ao consultar pedidos: ' + E.Message);
  end;
end;

procedure TfrmConsultaPedidos.btnPesquisarClick(Sender: TObject);
begin
  ConsultarPedidos;
end;

procedure TfrmConsultaPedidos.btnSairClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmConsultaPedidos.btnBuscarClienteClick(Sender: TObject);
begin
  PesquisaCodigoCliente;
end;

procedure TfrmConsultaPedidos.edtCodigoClienteExit(Sender: TObject);
begin
  if Trim(edtCodigoCliente.Text) = '' then
  begin
    edtNomeCliente.Text := '';
    Exit;
  end;

end;

procedure TfrmConsultaPedidos.PesquisaCodigoCliente;
var
  CodigoCliente: Integer;
  Cliente: ICliente;
begin
  CodigoCliente := StrToIntDef(edtCodigoCliente.Text, 0);
  if CodigoCliente > 0 then
  begin
    try
      Cliente := FController.BuscarClientePorCodigo(CodigoCliente);
      if Assigned(Cliente) then
        edtNomeCliente.Text := Cliente.Nome
      else
      begin
        ShowMessage('Cliente não encontrado.');
        edtNomeCliente.Text := '';
        edtCodigoCliente.SetFocus;
      end;
    except
      on E: Exception do
      begin
        ShowMessage('Erro ao buscar cliente: ' + E.Message);
        edtNomeCliente.Text := '';
      end;
    end;
  end
  else
  begin
    ShowMessage('Código do cliente inválido.');
    edtNomeCliente.Text := '';
    edtCodigoCliente.SetFocus;
  end;
end;

procedure TfrmConsultaPedidos.chkTodosPedidosClick(Sender: TObject);
begin
  HabilitarFiltros(not chkTodosPedidos.Checked);

  if chkTodosPedidos.Checked then
  begin
    edtCodigoCliente.Text := '';
    edtNomeCliente.Text := '';
  end;
end;

procedure TfrmConsultaPedidos.DBGridPedidosClick(Column: TColumn);
begin
  if not FDMemTable.IsEmpty then
  begin
    CarregarItensDoGrid(FDMemTable.FieldByName('NumeroPedido').AsInteger);
  end;
end;

procedure TfrmConsultaPedidos.CarregarItensDoGrid(ANumeroPedido: Integer);
var
  ListaItens: TList<IItemPedido>;
  Item: IItemPedido;
begin
  try
    FDMemTableItens.Close;
    FDMemTableItens.Open;
    FDMemTableItens.EmptyDataSet;

    ListaItens := FController.ListarItensPorPedido(ANumeroPedido);

    if Assigned(ListaItens) then
    begin
      try
        for Item in ListaItens do
        begin
          FDMemTableItens.Append;
          FDMemTableItens.FieldByName('CodigoProduto').AsInteger := Item.CodigoProduto;
          FDMemTableItens.FieldByName('NomeProduto').AsString := Item.DescricaoProduto;
          FDMemTableItens.FieldByName('Quantidade').AsFloat := Item.Quantidade;
          FDMemTableItens.FieldByName('ValorUnitario').AsCurrency := Item.ValorUnitario;
          FDMemTableItens.FieldByName('ValorTotal').AsCurrency := Item.TotalItem;
          FDMemTableItens.Post;
        end;
      finally
        ListaItens.Free;
      end;
    end;

    FDMemTableItens.First;
  except
    on E: Exception do
      ShowMessage('Erro ao carregar itens do pedido: ' + E.Message);
  end;
end;

end.